from datetime import date

from fastapi import APIRouter, Depends
from sqlalchemy import func
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.database import get_db
from app.dependencies import get_current_user
from app.models import Budget, Category, CategoryType, Transaction, User
from app.schemas import BudgetStatus, BudgetUpdate

router = APIRouter(prefix="/budget", tags=["budget"])

DEFAULT_LIMIT = 3_000_000


def _get_or_create(db: Session, user_id: int) -> Budget:
    budget = db.query(Budget).filter(Budget.user_id == user_id).first()
    if budget is not None:
        return budget
    budget = Budget(user_id=user_id, monthly_limit=DEFAULT_LIMIT)
    db.add(budget)
    try:
        db.commit()
    except IntegrityError:
        # Another request created it first (unique user_id); use that row.
        db.rollback()
        return db.query(Budget).filter(Budget.user_id == user_id).one()
    db.refresh(budget)
    return budget


def _current_month_bounds() -> tuple[date, date, str]:
    today = date.today()
    start = date(today.year, today.month, 1)
    end = (
        date(today.year + 1, 1, 1)
        if today.month == 12
        else date(today.year, today.month + 1, 1)
    )
    return start, end, start.strftime("%Y-%m")


def _status(db: Session, budget: Budget) -> BudgetStatus:
    start, end, month = _current_month_bounds()
    spent = (
        db.query(func.coalesce(func.sum(Transaction.amount), 0))
        .join(Category)
        .filter(
            Transaction.user_id == budget.user_id,
            Category.type == CategoryType.EXPENSE,
            Transaction.transaction_date >= start,
            Transaction.transaction_date < end,
        )
        .scalar()
    )

    limit = float(budget.monthly_limit)
    pct = (float(spent) / limit * 100) if limit > 0 else 0.0
    return BudgetStatus(
        monthly_limit=budget.monthly_limit,
        spent=spent,
        remaining=budget.monthly_limit - spent,
        percentage=round(pct, 1),
        month=month,
    )


@router.get("", response_model=BudgetStatus)
def get_budget(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return _status(db, _get_or_create(db, current_user.id))


@router.put("", response_model=BudgetStatus)
def update_budget(
    payload: BudgetUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    budget = _get_or_create(db, current_user.id)
    budget.monthly_limit = payload.monthly_limit
    db.commit()
    db.refresh(budget)
    return _status(db, budget)
