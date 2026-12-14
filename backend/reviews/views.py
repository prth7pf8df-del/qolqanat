from rest_framework import generics, permissions
from .models import Review
from .serializers import ReviewSerializer


class ReviewListCreateView(generics.ListCreateAPIView):
    serializer_class = ReviewSerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]

    def get_queryset(self):
        qs = Review.objects.select_related('customer', 'provider', 'provider__user', 'order')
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
