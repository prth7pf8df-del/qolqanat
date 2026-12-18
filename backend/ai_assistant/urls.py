
from django.urls import path
from .views import (
    AssistantConversationListCreateView, AssistantConversationDetailView, QuickAskView,
    VisionAnalyzeView, ProblemAnalysisListView, PriceEstimateView, PriceEstimateListView
)

urlpatterns = [
    path('assistant/conversations/', AssistantConversationListCreateView.as_view()),
    path('assistant/conversations/<int:pk>/', AssistantConversationDetailView.as_view()),
    path('assistant/quick-ask/', QuickAskView.as_view()),
    path('vision/analyze/', VisionAnalyzeView.as_view()),
    path('vision/analyses/', ProblemAnalysisListView.as_view()),
    path('price-estimates/', PriceEstimateListView.as_view()),
    path('price-estimates/create/', PriceEstimateView.as_view()),
]
