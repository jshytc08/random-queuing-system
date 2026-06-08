from fastapi import APIRouter
from app.route.route import router as queue_router

api_router = APIRouter()
api_router.include_router(queue_router, prefix="/queue", tags=["Queue"])