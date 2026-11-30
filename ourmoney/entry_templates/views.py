from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from households.permissions import IsHouseholdAdminOrReadOnly

from . import selectors, services
from .serializers import EntryTemplateFilterSerializer, EntryTemplateSerializer


class EntryTemplateListView(APIView):
    permission_classes = [IsHouseholdAdminOrReadOnly]

    def get(self, request):
        filters = EntryTemplateFilterSerializer(data=request.query_params)
        filters.is_valid(raise_exception=True)
        entry_templates = selectors.household_entry_templates(
            household_id=request.user.household_id, **filters.validated_data
        )

        return Response(
            EntryTemplateSerializer(entry_templates, many=True, context={'request': request}).data
        )

    def post(self, request):
        serializer = EntryTemplateSerializer(data=request.data, context={'request': request})
        serializer.is_valid(raise_exception=True)
        entry_template = services.create_entry_template(
            household_id=request.user.household_id, data=serializer.validated_data
        )

        return Response(
            EntryTemplateSerializer(entry_template, context={'request': request}).data,
            status=status.HTTP_201_CREATED,
        )


class EntryTemplateDetailView(APIView):
    permission_classes = [IsHouseholdAdminOrReadOnly]

    def patch(self, request, pk):
        entry_template = get_object_or_404(
            selectors.household_entry_templates(household_id=request.user.household_id), pk=pk
        )

        serializer = EntryTemplateSerializer(
            entry_template, data=request.data, partial=True, context={'request': request}
        )
        serializer.is_valid(raise_exception=True)

        entry_template = services.update_entry_template(
            entry_template=entry_template, data=serializer.validated_data
        )

        return Response(
            EntryTemplateSerializer(entry_template, context={'request': request}).data,
        )

    def delete(self, request, pk):
        entry_template = get_object_or_404(
            selectors.household_entry_templates(household_id=request.user.household_id), pk=pk
        )
        services.delete_entry_template(entry_template=entry_template)
        return Response(status=status.HTTP_204_NO_CONTENT)
