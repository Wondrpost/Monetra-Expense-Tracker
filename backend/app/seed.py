"""Seed data: base Indonesian categories and demo transactions."""
from datetime import date

from sqlalchemy.orm import Session

from app.models import Category, CategoryType, Transaction

BASE_CATEGORIES = [
    # Income
    {"name": "Gaji", "type": CategoryType.INCOME, "icon": "wallet"},
    {"name": "Bonus", "type": CategoryType.INCOME, "icon": "gift"},
    {"name": "Investasi", "type": CategoryType.INCOME, "icon": "trending_up"},
    {"name": "Lainnya (Masuk)", "type": CategoryType.INCOME, "icon": "add_circle"},
    # Expense
    {"name": "Makanan & Minuman", "type": CategoryType.EXPENSE, "icon": "restaurant"},
    {"name": "Transportasi", "type": CategoryType.EXPENSE, "icon": "directions_car"},
    {"name": "Tagihan", "type": CategoryType.EXPENSE, "icon": "receipt"},
    {"name": "Belanja", "type": CategoryType.EXPENSE, "icon": "shopping_bag"},
    {"name": "Hiburan", "type": CategoryType.EXPENSE, "icon": "movie"},
    {"name": "Kesehatan", "type": CategoryType.EXPENSE, "icon": "local_hospital"},
    {"name": "Lainnya (Keluar)", "type": CategoryType.EXPENSE, "icon": "more_horiz"},
]


def seed_categories(db: Session) -> None:
    """Insert base categories only if the table is empty."""
    if db.query(Category).count() > 0:
        return
    db.add_all(Category(**c) for c in BASE_CATEGORIES)
    db.commit()


def seed_demo_transactions(db: Session, user_id: int) -> int:
    """Insert 10 realistic transactions this month for a user with none.

    Returns the number of transactions created (0 if the user already had data).
    """
    if db.query(Transaction).filter(Transaction.user_id == user_id).count() > 0:
        return 0

    # Make sure categories exist first.
    seed_categories(db)

    def cat(name: str) -> Category:
        return db.query(Category).filter(Category.name == name).one()

    today = date.today()

    def d(day: int) -> date:
        day = min(day, 28)
        return date(today.year, today.month, day)

    demo = [
        (cat("Gaji"), 8_500_000, "Gaji bulanan", d(1)),
        (cat("Tagihan"), 350_000, "Tagihan internet", d(3)),
        (cat("Makanan & Minuman"), 35_000, "Makan siang", d(4)),
        (cat("Makanan & Minuman"), 28_000, "Kopi", d(5)),
        (cat("Transportasi"), 24_000, "Ojek online", d(5)),
        (cat("Belanja"), 150_000, "Belanja bulanan", d(7)),
        (cat("Hiburan"), 54_000, "Langganan streaming", d(8)),
        (cat("Transportasi"), 50_000, "Bensin", d(10)),
        (cat("Makanan & Minuman"), 42_000, "Makan malam", d(12)),
        (cat("Kesehatan"), 85_000, "Vitamin", d(14)),
    ]

    db.add_all(
        Transaction(
            user_id=user_id,
            category_id=c.id,
            amount=amount,
            note=note,
            transaction_date=when,
        )
        for c, amount, note, when in demo
    )
    db.commit()
    return len(demo)
