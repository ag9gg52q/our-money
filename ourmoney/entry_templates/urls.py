from django.urls import path

from . import views

urlpatterns = [
    path('', views.EntryTemplateListView.as_view(), name='entry-template-list'),
    path('<uuid:pk>/', views.EntryTemplateDetailView.as_view(), name='entry-template-detail'),
]
