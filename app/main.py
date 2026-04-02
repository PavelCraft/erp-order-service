"""
Главный модуль приложения.
Настройка FastAPI, подключение роутеров, управление жизненным циклом.
"""

from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api import orders, products
from app.db import Base, engine


@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Управление жизненным циклом приложения.

    При старте не выполняет никаких действий, так как схема и данные
    инициализируются на стороне PostgreSQL (через init SQL / dump).

    При остановке корректно закрывает соединения с базой данных.

    Args:
        app: Экземпляр FastAPI
    """
    print("Starting up...")
    yield
    print("Shutting down...")
    await engine.dispose()


app = FastAPI(title="ERP Order Service", lifespan=lifespan)

# Подключаем роутеры
app.include_router(orders.router, tags=["Orders"])
app.include_router(products.router, tags=["Products"])


@app.get("/")
async def root() -> dict:
    """
    Корневой эндпоинт.

    Returns:
        dict: Приветственное сообщение и ссылка на документацию
    """
    return {"message": "ERP Order Service", "docs": "/docs"}
