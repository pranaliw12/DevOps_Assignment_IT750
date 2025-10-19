from django.shortcuts import render, redirect
from .models import Login
from .forms import RegisterForm

def login_view(request):
    msg = ""
    if request.method == "POST":
        username = request.POST.get("username")
        password = request.POST.get("password")
        try:
            user = Login.objects.get(username=username)
            if user.password == password:
                request.session['username'] = username
                return redirect('home')
            else:
                msg = "Invalid credentials"
        except Login.DoesNotExist:
            msg = "Invalid credentials"
    return render(request, "accounts/login.html", {"msg": msg})

def register_view(request):
    form = RegisterForm(request.POST or None)
    if request.method == "POST" and form.is_valid():
        username = form.cleaned_data['username']
        password = form.cleaned_data['password']
        Login.objects.create(username=username, password=password)
        return redirect('login')
    return render(request, "accounts/register.html", {"form": form})

def home_view(request):
    username = request.session.get('username')
    if not username:
        return redirect('login')
    return render(request, "accounts/home.html", {"username": username})

def logout_view(request):
    request.session.flush()
    return redirect('login')
