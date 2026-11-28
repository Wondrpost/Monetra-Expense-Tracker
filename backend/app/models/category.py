import enum

from sqlalchemy import Enum as SQLEnum
from sqlalchemy import Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class CategoryType(str, enum.Enum):
    INCOME = "INCOME"
    EXPENSE = "EXPENSE"


class Category(Base):
    __tablename__ = "categories"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    type: Mapped[CategoryType] = mapped_column(
        SQLEnum(CategoryType, name="category_type"), nullable=False
    )
    icon: Mapped[str | None] = mapped_column(String(50), nullable=True)

    transactions = relationship(
        "Transaction", back_populates="category", cascade="all, delete-orphan"
    )
