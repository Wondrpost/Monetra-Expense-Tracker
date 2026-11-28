from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field


class BudgetUpdate(BaseModel):
    # Matches the Numeric(14, 2) column, so oversized values get 422, not 500.
    monthly_limit: Decimal = Field(gt=0, max_digits=14, decimal_places=2)


class BudgetStatus(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    monthly_limit: Decimal
    spent: Decimal
    remaining: Decimal
    percentage: float  # 0..100+ (can exceed 100 when over budget)
    month: str  # YYYY-MM
