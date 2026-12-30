import logging

from django.contrib.auth import login, logout, update_session_auth_hash
from django.utils.decorators import method_decorator
from django.views.decorators.csrf import csrf_protect, ensure_csrf_cookie
from rest_framework import status
from rest_framework.authentication import TokenAuthentication
from rest_framework.authtoken.models import Token
from rest_framework.exceptions import ValidationError
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from . import services
from .serializers import (
    LoginSerializer,
    PasswordChangeSerializer,
    SignupSerializer,
    UserSerializer,
)

logger = logging.getLogger(__name__)


@method_decorator(ensure_csrf_cookie, name='dispatch')
class CsrfView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        return Response(status=status.HTTP_204_NO_CONTENT)


@method_decorator(csrf_protect, name='dispatch')
class SignupView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = SignupSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = services.register_user(**serializer.validated_data)
        return Response(UserSerializer(user).data, status=status.HTTP_201_CREATED)


@method_decorator(csrf_protect, name='dispatch')
class LoginView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data, context={'request': request})
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data['user']
        login(request, user)
        return Response(UserSerializer(user).data)


class LogoutView(APIView):
    def post(self, request):
        logout(request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class MeView(APIView):
    def get(self, request):
        return Response(UserSerializer(request.user).data)


class TokenLoginView(APIView):
    """Login pentru aplicația mobilă: întoarce un token în loc să creeze o sesiune."""

    authentication_classes = []
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data, context={'request': request})
        if not serializer.is_valid():
            logger.warning('Login pe token eșuat pentru „%s”.', request.data.get('username', ''))
            raise ValidationError(serializer.errors)
        user = serializer.validated_data['user']
        token = services.issue_token(user=user)
        return Response({'token': token.key, 'user': UserSerializer(user).data})


class TokenLogoutView(APIView):
    """Logout pentru aplicația mobilă: șterge token-ul, care nu mai poate fi folosit."""

    authentication_classes = [TokenAuthentication]

    def post(self, request):
        services.revoke_token(token=request.auth)
        return Response(status=status.HTTP_204_NO_CONTENT)


class PasswordChangeView(APIView):
    """Schimbarea parolei, pentru web (sesiune + CSRF) și pentru aplicația mobilă (token).

    Token-ul mobil vechi se șterge mereu. Dacă cererea vine chiar de pe telefon, acesta primește un
    token nou și rămâne logat; pe web, sesiunea curentă rămâne validă, iar celelalte se închid.
    """

    def post(self, request):
        serializer = PasswordChangeSerializer(data=request.data, context={'request': request})
        if not serializer.is_valid():
            if 'current_password' in serializer.errors:
                logger.warning(
                    'Schimbare de parolă refuzată pentru utilizatorul %s: parola actuală greșită.',
                    request.user.id,
                )
            raise ValidationError(serializer.errors)

        user = request.user
        services.change_password(user=user, new_password=serializer.validated_data['new_password'])
        if isinstance(request.auth, Token):
            token = services.issue_token(user=user)
            return Response({'token': token.key})
        update_session_auth_hash(request, user)
        return Response({})
