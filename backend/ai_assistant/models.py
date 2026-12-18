from django.db import models
from django.conf import settings


class AssistantConversation(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='assistant_conversations')
    title = models.CharField(max_length=200, blank=True)
    language = models.CharField(max_length=10, default='ru')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-updated_at']

    def __str__(self):
        return f"AIConversation({self.id}, {self.user_id})"


class AssistantMessage(models.Model):
    ROLE_USER = 'user'
    ROLE_ASSISTANT = 'assistant'
    ROLE_SYSTEM = 'system'
    ROLE_CHOICES = [(ROLE_USER, 'User'), (ROLE_ASSISTANT, 'Assistant'), (ROLE_SYSTEM, 'System')]

    conversation = models.ForeignKey(AssistantConversation, on_delete=models.CASCADE, related_name='messages')
    role = models.CharField(max_length=20, choices=ROLE_CHOICES)
    content = models.TextField()
    structured_data = models.JSONField(default=dict, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['created_at']


class ProblemAnalysis(models.Model):
    """Stores AI vision / text diagnosis result that can be attached to an order."""
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='problem_analyses')
    conversation = models.ForeignKey(AssistantConversation, on_delete=models.SET_NULL, null=True, blank=True, related_name='analyses')
    order = models.ForeignKey('orders.Order', on_delete=models.SET_NULL, null=True, blank=True, related_name='ai_analyses')
    input_text = models.TextField(blank=True)
    image = models.ImageField(upload_to='ai_analyses/', null=True, blank=True)
    detected_object = models.CharField(max_length=255, blank=True)
    possible_problem = models.CharField(max_length=255, blank=True)
    possible_causes = models.JSONField(default=list, blank=True)
    recommended_category = models.CharField(max_length=120, blank=True)
    recommended_category_slug = models.CharField(max_length=120, blank=True)
    required_skills = models.JSONField(default=list, blank=True)
    urgency = models.CharField(max_length=30, blank=True, default='normal')  # low/normal/high/emergency
    safe_initial_actions = models.JSONField(default=list, blank=True)
    additional_questions = models.JSONField(default=list, blank=True)
    confidence = models.FloatField(default=0)
    disclaimer = models.TextField(blank=True)
    raw_response = models.JSONField(default=dict, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']


class PriceEstimate(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='price_estimates')
    category = models.ForeignKey('catalog.Category', on_delete=models.SET_NULL, null=True, blank=True)
    service = models.ForeignKey('catalog.Service', on_delete=models.SET_NULL, null=True, blank=True)
    description = models.TextField(blank=True)
    area_sqm = models.FloatField(null=True, blank=True)
    quantity = models.FloatField(null=True, blank=True)
    estimated_hours = models.FloatField(null=True, blank=True)
    region = models.CharField(max_length=120, blank=True, default='Кызылорда')
    min_price = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    max_price = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    labor_cost = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    materials_cost = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    additional_costs = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    factors = models.JSONField(default=list, blank=True)
    needs_inspection = models.BooleanField(default=False)
    is_preliminary = models.BooleanField(default=True)
    based_on_orders_count = models.PositiveIntegerField(default=0)
    based_on_providers_count = models.PositiveIntegerField(default=0)
    raw_breakdown = models.JSONField(default=dict, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
