
from django.contrib import admin
from .models import AssistantConversation, AssistantMessage, ProblemAnalysis, PriceEstimate
admin.site.register(AssistantConversation)
admin.site.register(AssistantMessage)
admin.site.register(ProblemAnalysis)
admin.site.register(PriceEstimate)
