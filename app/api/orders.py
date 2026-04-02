"""
Эндпоинты для работы с заказами.
"""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.db import get_session
from app.models import Order, OrderItem, Product
from app.schemas import AddItemRequest

router = APIRouter()


@router.post(
    "/orders/{order_id}/items",
    summary="Добавить товар в заказ",
    description="""
    Добавляет товар в существующий заказ.
    
    Если товар уже есть в заказе, увеличивает его количество.
    Если товара нет в наличии, возвращает ошибку.
    
    Возвращаемые поля:
    - `status` — статус операции ("ok")
    - `order_id` — ID заказа
    - `product_id` — ID добавленного товара
    - `quantity` — добавленное количество
    - `new_stock` — остаток товара после списания
    """,
    response_description="Статус операции и информация о добавленном товаре",
)
async def add_item(
    order_id: int,
    payload: AddItemRequest,
    session: AsyncSession = Depends(get_session),
) -> dict:
    """
    Добавить товар в заказ.

    Args:
        order_id: ID заказа
        payload: Данные запроса (product_id, quantity)
        session: Сессия БД (инжектится через Depends)

    Returns:
        dict: Статус операции и информация о добавленном товаре

    Raises:
        HTTPException(404): Заказ или товар не найдены
        HTTPException(400): Недостаточно товара на складе
    """
    async with session.begin():

        # 1. Проверка заказа
        order = await session.get(Order, order_id)
        if not order:
            raise HTTPException(status_code=404, detail="Order not found")

        # 2. Товар с блокировкой
        result = await session.execute(
            select(Product).where(Product.id == payload.product_id).with_for_update()
        )
        product = result.scalar_one_or_none()

        if not product:
            raise HTTPException(status_code=404, detail="Product not found")

        # 3. Проверка остатка
        if product.stock < payload.quantity:
            raise HTTPException(status_code=400, detail="Not enough stock")

        # 4. Проверка позиции
        result = await session.execute(
            select(OrderItem).where(
                OrderItem.order_id == order_id,
                OrderItem.product_id == payload.product_id,
            )
        )
        order_item = result.scalar_one_or_none()

        # 5. UPSERT
        if order_item:
            order_item.quantity += payload.quantity
        else:
            session.add(
                OrderItem(
                    order_id=order_id,
                    product_id=payload.product_id,
                    quantity=payload.quantity,
                    price_at_moment=product.price,
                )
            )

        # 6. Списание остатка
        product.stock -= payload.quantity

    return {
        "status": "ok",
        "order_id": order_id,
        "product_id": payload.product_id,
        "quantity": payload.quantity,
        "new_stock": product.stock,
    }


@router.get(
    "/orders/{order_id}",
    summary="Получить заказ",
    description="""
    Возвращает полную информацию о заказе, включая список позиций.
    
    Возвращаемые поля:
    - `id` — ID заказа
    - `client_id` — ID клиента
    - `created_at` — дата и время создания
    - `items` — список позиций заказа:
        - `product_id` — ID товара
        - `product_name` — название товара
        - `quantity` — количество
        - `price_at_moment` — цена на момент заказа
        - `total` — сумма по позиции (цена × количество)
    - `total_sum` — общая сумма заказа
    """,
    response_description="Полная информация о заказе",
)
async def get_order(
    order_id: int,
    session: AsyncSession = Depends(get_session),
) -> dict:
    """
    Получить информацию о заказе с полным списком позиций.

    Args:
        order_id: ID заказа
        session: Сессия БД (инжектится через Depends)

    Returns:
        dict: Информация о заказе

    Raises:
        HTTPException(404): Заказ не найден
    """
    result = await session.execute(
        select(Order)
        .where(Order.id == order_id)
        .options(selectinload(Order.items).selectinload(OrderItem.product))
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    return {
        "id": order.id,
        "client_id": order.client_id,
        "created_at": order.created_at,
        "items": [
            {
                "product_id": item.product_id,
                "product_name": item.product.name,
                "quantity": item.quantity,
                "price_at_moment": float(item.price_at_moment),
                "total": float(item.price_at_moment * item.quantity),
            }
            for item in order.items
        ],
        "total_sum": sum(
            float(item.price_at_moment * item.quantity) for item in order.items
        ),
    }
