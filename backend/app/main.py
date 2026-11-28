from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app import models  # noqa: F401  (register models on Base.metadata)
from app.database import Base, SessionLocal, engine
from app.routers import auth, budget, categories, demo, transactions
from app.seed import seed_categories


@asynccontextmanager
async def lifespan(_: FastAPI):
    Base.metadata.create_all(bind=engine)
    with SessionLocal() as db:
        seed_categories(db)
    yield


app = FastAPI(title="Expense Tracker API", version="1.0.0", lifespan=lifespan)

# Open CORS for local development / demo (Flutter web runs on another port).
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(categories.router)
app.include_router(transactions.router)
app.include_router(budget.router)
app.include_router(demo.router)


@app.get("/health", tags=["health"])
def health():
    return {"status": "ok"}
