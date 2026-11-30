"""
URL configuration for ourmoney project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.1/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""

from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/v1/', include('core.urls')),
    path('api/v1/auth/', include('users.urls')),
    path('api/v1/households/', include('households.urls')),
    path('api/v1/categories/', include('categories.urls')),
    path('api/v1/', include('subcategories.urls')),
    path('api/v1/income-sources/', include('income_sources.urls')),
    path('api/v1/expenses/', include('expenses.urls')),
    path('api/v1/incomes/', include('incomes.urls')),
    path('api/v1/savings/', include('savings.urls')),
    path('api/v1/entry-templates/', include('entry_templates.urls')),
]
