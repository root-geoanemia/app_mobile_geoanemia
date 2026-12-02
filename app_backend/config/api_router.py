from django.conf import settings
from rest_framework.routers import DefaultRouter
from rest_framework.routers import SimpleRouter

from geoanemia_back.information.api.views.information_view import EventViewSet
from geoanemia_back.information.api.views.information_view import InformationViewSet
from geoanemia_back.survey.api.views.form_response_viewset import FormResponseViewSet
from geoanemia_back.survey.api.views.form_viewset import FormViewSet
from geoanemia_back.users.api.views import UserViewSet
from geoanemia_back.users.api.nurse_view import NurseListViewSet
from geoanemia_back.survey.api.views.import_viewset import FormImportTaskViewSet

router = DefaultRouter() if settings.DEBUG else SimpleRouter()

router.register("users", UserViewSet)
router.register(r'nurses', NurseListViewSet, basename='nurse-list')
router.register("information", InformationViewSet)
router.register("event", EventViewSet)
router.register("survey/form", FormViewSet, basename="survey-form")
router.register(
    "survey/form-response",
    FormResponseViewSet,
    basename="survey-form-response",
)
router.register("survey/imports", FormImportTaskViewSet, basename='survey-imports')

app_name = "api"
urlpatterns = router.urls
