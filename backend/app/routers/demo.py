from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.database import get_db
from app.dependencies import get_current_user
from app.models import User
from app.seed import seed_demo_transactions

router = APIRouter(tags=["demo"])


@router.post("/seed-demo")
def seed_demo(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Fill the current user's account with demo transactions if it is empty."""
    created = seed_demo_transactions(db, current_user.id)
    if created == 0:
        return {"seeded": False, "created": 0, "detail": "User already has transactions"}
    return {"seeded": True, "created": created}
