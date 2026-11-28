from datetime import date, datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.category import CategoryOut


class TransactionCreate(BaseModel):
    category_id: int
    amount: Decimal = Field(
        gt=0, max_digits=14, decimal_places=2, description="Must be greater than 0"
    )
    note: str | None = Field(default=None, max_length=255)
    transaction_date: date


class TransactionOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    category_id: int
    amount: Decimal
    note: str | None
    transaction_date: date
    created_at: datetime
    category: CategoryOut


class TransactionSummary(BaseModel):
    total_income: Decimal
    total_expense: Decimal
    balance: Decimal
