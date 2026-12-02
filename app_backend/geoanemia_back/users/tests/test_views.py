"""Vistas Django (HTML) de users: detalle, redirect y update."""

from http import HTTPStatus

import pytest
from django.conf import settings
from django.contrib.auth.models import AnonymousUser
from django.http import HttpResponseRedirect
from django.test import RequestFactory
from django.urls import reverse

from geoanemia_back.users.models import User
from geoanemia_back.users.tests.factories import UserFactory
from geoanemia_back.users.views import UserRedirectView
from geoanemia_back.users.views import UserUpdateView
from geoanemia_back.users.views import user_detail_view

pytestmark = pytest.mark.django_db


class TestUserUpdateView:
    def test_get_success_url(self, user: User, rf: RequestFactory):
        view = UserUpdateView()
        request = rf.get("/fake-url/")
        request.user = user
        view.request = request
        assert view.get_success_url() == f"/users/{user.pk}/"

    def test_get_object(self, user: User, rf: RequestFactory):
        view = UserUpdateView()
        request = rf.get("/fake-url/")
        request.user = user
        view.request = request
        assert view.get_object() == user

    def test_requires_login(self, client):
        response = client.get(reverse("users:update"))
        assert response.status_code == HTTPStatus.FOUND
        assert response.url.startswith(reverse(settings.LOGIN_URL))

    @pytest.mark.xfail(
        strict=True,
        reason="BUG-10: UserUpdateView.fields=['name'] pero User no tiene 'name' => FieldError/500 (users/views.py:26)",
    )
    def test_update_page_renders_for_authenticated_user(self, client, user: User):
        client.force_login(user)
        assert client.get(reverse("users:update")).status_code == HTTPStatus.OK


class TestUserRedirectView:
    def test_get_redirect_url(self, user: User, rf: RequestFactory):
        view = UserRedirectView()
        request = rf.get("/fake-url")
        request.user = user
        view.request = request
        assert view.get_redirect_url() == f"/users/{user.pk}/"


class TestUserDetailView:
    def test_authenticated(self, user: User, rf: RequestFactory):
        request = rf.get("/fake-url/")
        request.user = UserFactory()
        response = user_detail_view(request, pk=user.pk)
        assert response.status_code == HTTPStatus.OK

    def test_not_authenticated(self, user: User, rf: RequestFactory):
        request = rf.get("/fake-url/")
        request.user = AnonymousUser()
        response = user_detail_view(request, pk=user.pk)
        login_url = reverse(settings.LOGIN_URL)
        assert isinstance(response, HttpResponseRedirect)
        assert response.status_code == HTTPStatus.FOUND
        assert response.url == f"{login_url}?next=/fake-url/"
