"""Route requests to the notes page and the metrics endpoint."""

from django.urls import path

from notes.views import note_list

from .metrics import metrics

urlpatterns = [
    path("", note_list, name="note-list"),
    path("metrics", metrics, name="metrics"),
]
