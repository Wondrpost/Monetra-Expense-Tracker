from datetime import date

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.dependencies import get_current_user
from app.models import Category, CategoryType, Transaction, User
from app.schemas import TransactionCreate, TransactionOut, TransactionSummary

router = APIRouter(prefix="/transactions", tags=["transactions"])


def _month_bounds(month: str) -> tuple[date, date]:
    """Return [start, end) for a 'YYYY-MM' string."""
    try:
        year, mon = (int(x) for x in month.split("-"))
        start = date(year, mon, 1)
    except (ValueError, TypeError):
        raise HTTPException(status_code=422, detail="month must be 'YYYY-MM'")
    end = date(year + 1, 1, 1) if mon == 12 else date(year, mon + 1, 1)
    return start, end


@router.get("", response_model=list[TransactionOut])
def list_transactions(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    search: str | None = Query(None, description="Text search on note (ILIKE)"),
    type: CategoryType | None = Query(None, description="INCOME or EXPENSE"),
    month: str | None = Query(None, description="Filter by month, YYYY-MM"),
):
    q = (
        db.query(Transaction)
        .join(Category)
        .options(joinedload(Transaction.category))
        .filter(Transaction.user_id == current_user.id)
    )

    if search:
        q = q.filter(Transaction.note.ilike(f"%{search}%"))
    if type is not None:
        q = q.filter(Category.type == type)
    if month:
        start, end = _month_bounds(month)
        q = q.filter(
            Transaction.transaction_date >= start,
            Transaction.transaction_date < end,
        )

    return q.order_by(
        Transaction.transaction_date.desc(), Transaction.id.desc()
    ).all()


@router.get("/summary", response_model=TransactionSummary)
def summary(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    rows = (
        db.query(Category.type, func.coalesce(func.sum(Transaction.amount), 0))
        .join(Transaction, Transaction.category_id == Category.id)
        .filter(Transaction.user_id == current_user.id)
        .group_by(Category.type)
        .all()
    )
    totals = {t: amt for t, amt in rows}
    income = totals.get(CategoryType.INCOME, 0)
    expense = totals.get(CategoryType.EXPENSE, 0)
    return TransactionSummary(
        total_income=income,
        total_expense=expense,
        balance=income - expense,
    )


@router.post("", response_model=TransactionOut, status_code=201)
def create_transaction(
    payload: TransactionCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    category = db.get(Category, payload.category_id)
    if category is None:
        raise HTTPException(status_code=404, detail="Category not found")

    tx = Transaction(
        user_id=current_user.id,
        category_id=payload.category_id,
        amount=payload.amount,
        note=payload.note,
        transaction_date=payload.transaction_date,
    )
    db.add(tx)
    db.commit()
    db.refresh(tx)
    # Re-load with the category relationship for the response.
    return (
        db.query(Transaction)
        .options(joinedload(Transaction.category))
        .filter(Transaction.id == tx.id)
        .one()
    )


@router.delete("/{tx_id}", status_code=204)
def delete_transaction(
    tx_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    # 404 (not 403) for other users' rows, so ids of others are not revealed.
    tx = (
        db.query(Transaction)
        .filter(Transaction.id == tx_id, Transaction.user_id == current_user.id)
        .first()
    )
    if tx is None:
        raise HTTPException(status_code=404, detail="Transaction not found")
    db.delete(tx)
    db.commit()
