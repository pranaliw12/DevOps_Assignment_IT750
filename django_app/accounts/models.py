from django.db import models

class Login(models.Model):
    username = models.CharField(max_length=255, primary_key=True)
    password = models.CharField(max_length=255)

    class Meta:
        db_table = "login"
