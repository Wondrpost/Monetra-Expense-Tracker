from sqlalchemy import ForeignKey, Integer, Numeric
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class Budget(Base):
    """Monthly budget target. One row per user."""

    __tablename__ = "budgets"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
        unique=True,  # one budget per user
    )
    monthly_limit: Mapped[float] = mapped_column(
        Numeric(14, 2), nullable=False, default=3_000_000
    )
