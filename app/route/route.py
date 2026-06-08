from fastapi import APIRouter, Query, Body
from app.db.database import db_queue

router = APIRouter()

@router.get("/status")
def get_status():
    return db_queue.get_matrix()

@router.post("/checkin")
def checkin_slip(
    ref_num: str = Query(None),
    name: str = Query(None),
    service: str = Query("General Service"),
    is_booked: bool = Query(False)
):
    return db_queue.process_slip_checkin(ref_num, name, service, is_booked)

@router.post("/next")
def next_ticket(counter_id: str = Body(..., embed=True)):
    ticket = db_queue.dispatch_next(counter_id)
    return {"ticket": ticket, "status": db_queue.get_matrix()}

@router.post("/complete")
def complete_ticket(counter_id: str = Body(..., embed=True)):
    res = db_queue.close_ticket(counter_id)
    return {"success": True if res else False, "status": db_queue.get_matrix()}