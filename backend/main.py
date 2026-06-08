from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse
from api.api import api_router
import os

app = FastAPI(title="OSM Queuing System")

app.include_router(api_router, prefix="/api")

current_dir = os.path.dirname(os.path.abspath(__file__))
root_dir = os.path.abspath(os.path.join(current_dir, "..", ".."))
frontend_dir = os.path.join(root_dir, "frontend")
template_dir = os.path.join(frontend_dir, "template")

# Serve CSS & JS
app.mount("/static", StaticFiles(directory=os.path.join(frontend_dir, "static")), name="static")

# Core Page Routers
@app.get("/")
def home_hub():
    return FileResponse(os.path.join(template_dir, "index.html"))

@app.get("/kiosk")
def customer_kiosk():
    return FileResponse(os.path.join(template_dir, "kiosk.html"))

@app.get("/counter")
def agent_counter():
    return FileResponse(os.path.join(template_dir, "counter.html"))

@app.get("/monitor")
def public_monitor():
    return FileResponse(os.path.join(template_dir, "monitor.html"))

@app.get("/queue")
def queue_management():
    return FileResponse(os.path.join(template_dir, "queue.html"))

@app.get("/appointment_slip")
def appointment_slip():
    return FileResponse(os.path.join(template_dir, "appointment_slip.html"))

@app.get("/analytics")
def read_analytics():
    return FileResponse(os.path.join(template_dir, "analytics.html"))

@app.get("/announcer")
def read_announcer():
    return FileResponse(os.path.join(template_dir, "announcer.html"))

@app.get("/settings")
def read_settings():
    return FileResponse(os.path.join(template_dir, "settings.html"))

@app.get("/feedback")
def read_feedback():
    return FileResponse(os.path.join(template_dir, "feedback.html"))