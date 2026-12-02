import pytest
from rest_framework.test import APIRequestFactory

from geoanemia_back.users.api.views import UserViewSet
from geoanemia_back.users.models import User


class TestUserViewSet:
    @pytest.fixture
    def api_rf(self) -> APIRequestFactory:
        return APIRequestFactory()

    def test_get_queryset_only_returns_the_authenticated_user(self, user: User, api_rf: APIRequestFactory):
        from geoanemia_back.users.tests.factories import UserFactory

        UserFactory()  # otro usuario: no debe aparecer
        view = UserViewSet()
        request = api_rf.get("/fake-url/")
        request.user = user
        view.request = request
        assert list(view.get_queryset()) == [user]

    def test_me(self, user: User, api_rf: APIRequestFactory):
        view = UserViewSet()
        request = api_rf.get("/fake-url/")
        request.user = user
        view.request = request
        view.format_kwarg = None
        view.action = "me"
        response = view.me(request)  # type: ignore[call-arg, arg-type, misc]
        assert response.data["url"] == f"http://testserver/api/users/{user.pk}/"
