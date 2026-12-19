from django import forms
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import transaction
from rest_framework import generics, permissions, serializers
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from .models import Review, ReviewPhoto
from .serializers import ReviewSerializer

# Multipart field name for each kind of photo.
PHOTO_FIELDS = {
    ReviewPhoto.KIND_BEFORE: 'before_photos',
    ReviewPhoto.KIND_AFTER: 'after_photos',
}
MAX_PHOTO_BYTES = 10 * 1024 * 1024


class ReviewListCreateView(generics.ListCreateAPIView):
    serializer_class = ReviewSerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get_queryset(self):
        qs = Review.objects.select_related('customer', 'provider', 'provider__user', 'order').prefetch_related('photos')
        provider = self.request.query_params.get('provider')
        order = self.request.query_params.get('order')
        mine = self.request.query_params.get('mine')
        if provider:
            qs = qs.filter(provider_id=provider)
        if order:
            qs = qs.filter(order_id=order)
        if mine == 'true' and self.request.user.is_authenticated:
            qs = qs.filter(customer=self.request.user)
        return qs

    def _uploaded_photos(self):
        photos = []
        for kind, field in PHOTO_FIELDS.items():
            files = self.request.FILES.getlist(field)
            if len(files) > ReviewPhoto.MAX_PER_KIND:
                raise serializers.ValidationError({field: f'Не больше {ReviewPhoto.MAX_PER_KIND} фото.'})
            for f in files:
                if f.size > MAX_PHOTO_BYTES:
                    raise serializers.ValidationError({field: 'Фото должно быть меньше 10 МБ.'})
                try:
                    # Opens the file with Pillow: anything that is not an image is refused.
                    forms.ImageField().clean(f)
                except DjangoValidationError:
                    raise serializers.ValidationError({field: 'Можно прикрепить только фото.'})
                f.seek(0)
                photos.append((kind, f))
        return photos

    def perform_create(self, serializer):
        photos = self._uploaded_photos()
        with transaction.atomic():
            review = serializer.save()
            for kind, f in photos:
                ReviewPhoto.objects.create(review=review, kind=kind, image=f)
