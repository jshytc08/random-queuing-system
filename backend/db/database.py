import time

class AppointmentQueueEngine:
    def __init__(self):
        # Queues broken down by schedule status channels
        self.queues = {
            "APPT": [],  # Verified Scheduled Appointments (High Priority)
            "REG": []    # Regular/Walk-in Registrations
        }
        self.counters = {"APPT": 0, "REG": 0}
        self.tickets_db = {}
        self.serving_state = {}

    def process_slip_checkin(self, ref_num: str, client_name: str, service_type: str, has_appointment: bool):
        # Format code sequence based on appointment confirmation state
        prefix = "APT" if has_appointment else "REG"
        self.counters[prefix] += 1
        ticket_id = f"{prefix}-{self.counters[prefix]:03d}"
        
        ticket_data = {
            "ticket_id": ticket_id,
            "reference_number": ref_num if ref_num else f"WALK-{int(time.time())}",
            "client_name": client_name or "Walk-in Guest",
            "service_type": service_type,
            "has_appointment": has_appointment,
            "checkin_time": time.strftime("%H:%M:%S"),
            "status": "Pending"
        }
        
        self.tickets_db[ticket_id] = ticket_data
        target_queue = "APPT" if has_appointment else "REG"
        self.queues[target_queue].append(ticket_id)
        return ticket_data

    def dispatch_next(self, counter_id: str):
        # Appointments always clear first sequentially
        target_q = None
        if self.queues["APPT"]:
            target_q = "APPT"
        elif self.queues["REG"]:
            target_q = "REG"
            
        if not target_q:
            return None
            
        ticket_id = self.queues[target_q].pop(0)
        ticket = self.tickets_db[ticket_id]
        ticket["status"] = "Serving"
        self.serving_state[counter_id] = ticket
        return ticket

    def close_ticket(self, counter_id: str):
        if counter_id in self.serving_state:
            ticket = self.serving_state.pop(counter_id)
            ticket["status"] = "Completed"
            return ticket
        return None

    def get_matrix(self):
        return {
            "counts": {cat: len(items) for cat, items in self.queues.items()},
            "serving": {counter: {
                "ticket_id": tk["ticket_id"],
                "client_name": tk["client_name"],
                "service_type": tk["service_type"]
            } for counter, tk in self.serving_state.items()}
        }

db_queue = AppointmentQueueEngine()