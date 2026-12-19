
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.urls import re_path
from django.views.static import serve as serve_media
from django.http import JsonResponse

def media(request, path):
    return serve_media(request, path, document_root=settings.MEDIA_ROOT)


def health(_request):
    return JsonResponse({'status': 'ok', 'service': 'qolqanat-api'})

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/health/', health),
    path('api/auth/', include('accounts.urls')),
    path('api/', include('catalog.urls')),
    path('api/', include('orders.urls')),
    path('api/', include('chatapp.urls')),
    path('api/', include('payments.urls')),
    path('api/', include('notifications.urls')),
    path('api/', include('reviews.urls')),
    path('api/ai/', include('ai_assistant.urls')),
    path('api/home/', include('home.urls')),
]

# Uploaded photos are served by the app itself, in production too: there is
# no separate file server, and the volume is only reachable from here.
urlpatterns += [
    re_path(r'^media/(?P<path>.*)$', media),
]
