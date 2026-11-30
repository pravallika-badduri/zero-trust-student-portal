from fastapi import Depends, FastAPI, Request
from pydantic import BaseModel
from src.security import verify_jwt_token, verify_whatsapp_signature

app = FastAPI(title="Zero-Trust Student Enrollment & WhatsApp Notification API")

# In-memory store for demonstration (connects to isolated PostgreSQL subnet in production)
ENROLLMENTS = []


class EnrollmentRequest(BaseModel):
    student_id: str
    course_track: str
    whatsapp_number: str


@app.get("/health")
def health_check():
    return {"status": "healthy", "zero_trust_mode": "enforced"}


@app.post("/api/v1/enroll", status_code=201)
def enroll_student(
    payload: EnrollmentRequest,
    user: dict = Depends(verify_jwt_token),
):
    record = {
        "student_id": payload.student_id,
        "course_track": payload.course_track,
        "whatsapp_number": payload.whatsapp_number,
        "enrolled_by": user.get("sub", "unknown"),
        "notification_status": "QUEUED_FOR_WHATSAPP_WORKER",
    }
    ENROLLMENTS.append(record)
    return {"message": "Enrollment recorded securely", "data": record}


@app.post("/api/v1/webhooks/whatsapp")
async def whatsapp_webhook(request: Request):
    raw_body = await request.body()
    sig_header = request.headers.get("X-Hub-Signature-256")
    verify_whatsapp_signature(raw_body, sig_header)
    return {"status": "verified_and_processed"}