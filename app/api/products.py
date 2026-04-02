"""
Эндпоинты для работы с товарами.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_session
from app.models import Product

router = APIRouter()


@router.get(
    "/products",
    summary="Список товаров",
    description="""
    Возвращает список всех товаров с информацией об остатках на складе.
    
    Поля ответа:
    - `id` — уникальный идентификатор товара
    - `name` — название товара
    - `price` — текущая цена
    - `stock` — количество на складе
    - `category_id` — идентификатор категории товара
    """,
    response_description="Список товаров",
)
async def list_products(
    session: AsyncSession = Depends(get_session),
) -> list:
    """
    Получить список всех товаров с информацией об остатках.

    Args:
        session: Сессия БД (инжектится через Depends)

    Returns:
        list: Список товаров
    """
    result = await session.execute(select(Product).order_by(Product.id))
    products = result.scalars().all()

    return [
        {
            "id": p.id,
            "name": p.name,
            "price": float(p.price),
            "stock": p.stock,
            "category_id": p.category_id,
        }
        for p in products
    ]


@router.get(
    "/products/{product_id}",
    summary="Информация о товаре",
    description="""
    Возвращает детальную информацию о конкретном товаре.
    
    Поля ответа:
    - `id` — уникальный идентификатор товара
    - `name` — название товара
    - `price` — текущая цена
    - `stock` — количество на складе
    - `category_id` — идентификатор категории товара
    """,
    response_description="Детальная информация о товаре",
)
async def get_product(
    product_id: int,
    session: AsyncSession = Depends(get_session),
) -> dict:
    """
    Получить информацию о конкретном товаре.

    Args:
        product_id: ID товара
        session: Сессия БД (инжектится через Depends)

    Returns:
        dict: Информация о товаре

    Raises:
        HTTPException(404): Товар не найден
    """
    product = await session.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    return {
        "id": product.id,
        "name": product.name,
        "price": float(product.price),
        "stock": product.stock,
        "category_id": product.category_id,
    }
