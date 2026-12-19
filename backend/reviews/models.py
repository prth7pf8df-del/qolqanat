from django.db import models
from django.conf import settings
from django.core.validators import MinValueValidator, MaxValueValidator


class Review(models.Model):
    order = models.OneToOneField('orders.Order', on_delete=models.CASCADE, related_name='review')
    customer = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='reviews_given')
    provider = models.ForeignKey('accounts.ProviderProfile', on_delete=models.CASCADE, related_name='reviews')
    rating = models.PositiveSmallIntegerField(validators=[MinValueValidator(1), MaxValueValidator(5)])
    text = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"Review {self.rating} for order {self.order_id}"


class ReviewPhoto(models.Model):
    """A photo the customer attaches to a review: the problem before the work, or the result after it."""
    KIND_BEFORE = 'before'
    KIND_AFTER = 'after'
    KIND_CHOICES = [(KIND_BEFORE, 'До'), (KIND_AFTER, 'После')]
    MAX_PER_KIND = 4

    review = models.ForeignKey(Review, on_delete=models.CASCADE, related_name='photos')
    kind = models.CharField(max_length=10, choices=KIND_CHOICES)
    image = models.ImageField(upload_to='review_photos/')
    uploaded_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['kind', 'id']

    def __str__(self):
        return f"{self.get_kind_display()} photo for review {self.review_id}"
