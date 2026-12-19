
from rest_framework import serializers
from .models import AssistantConversation, AssistantMessage, ProblemAnalysis, PriceEstimate


class AssistantMessageSerializer(serializers.ModelSerializer):
    class Meta:
        model = AssistantMessage
        fields = ['id', 'role', 'content', 'structured_data', 'created_at']


class AssistantConversationSerializer(serializers.ModelSerializer):
    messages = AssistantMessageSerializer(many=True, read_only=True)
    class Meta:
        model = AssistantConversation
        fields = ['id', 'title', 'language', 'created_at', 'updated_at', 'messages']


class AssistantConversationListSerializer(serializers.ModelSerializer):
    last_message = serializers.SerializerMethodField()
    class Meta:
        model = AssistantConversation
        fields = ['id', 'title', 'language', 'created_at', 'updated_at', 'last_message']
    def get_last_message(self, obj):
        m = obj.messages.order_by('-created_at').first()
        return AssistantMessageSerializer(m).data if m else None


class QuickAskSerializer(serializers.Serializer):
    text = serializers.CharField()
    language = serializers.CharField(required=False, default='ru')
    conversation_id = serializers.IntegerField(required=False)
    city = serializers.CharField(required=False, allow_blank=True)


class VisionAnalyzeSerializer(serializers.Serializer):
    text = serializers.CharField(required=False, allow_blank=True, default='')
    language = serializers.CharField(required=False, default='ru')
    conversation_id = serializers.IntegerField(required=False, allow_null=True)
    city = serializers.CharField(required=False, allow_blank=True)


class ProblemAnalysisSerializer(serializers.ModelSerializer):
    image_url = serializers.SerializerMethodField()
    class Meta:
        model = ProblemAnalysis
        fields = [
            'id','conversation','order','input_text','image','image_url','detected_object','possible_problem',
            'possible_causes','recommended_category','recommended_category_slug','required_skills','urgency',
            'safe_initial_actions','additional_questions','confidence','disclaimer','created_at'
        ]
        read_only_fields = fields
    def get_image_url(self, obj):
        req = self.context.get('request')
        if obj.image and req:
            return req.build_absolute_uri(obj.image.url)
        return obj.image.url if obj.image else None


class PriceEstimateRequestSerializer(serializers.Serializer):
    category_id = serializers.IntegerField(required=False)
    service_id = serializers.IntegerField(required=False)
    description = serializers.CharField(required=False, allow_blank=True, default='')
    area_sqm = serializers.FloatField(required=False)
    quantity = serializers.FloatField(required=False)
    estimated_hours = serializers.FloatField(required=False)
    region = serializers.CharField(required=False, default='Кызылорда')
    # When set, the estimate is also added to this AI conversation so it
    # shows in the chat history next to the photo analysis.
    conversation_id = serializers.IntegerField(required=False)


class PriceEstimateSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source='category.name', read_only=True, default='')
    service_name = serializers.CharField(source='service.name', read_only=True, default='')
    class Meta:
        model = PriceEstimate
        fields = ['id','category','category_name','service','service_name','description','area_sqm','quantity','estimated_hours','region','min_price','max_price','labor_cost','materials_cost','additional_costs','factors','needs_inspection','is_preliminary','based_on_orders_count','based_on_providers_count','created_at']
