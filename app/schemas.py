"""
Pydantic схемы для валидации данных.
Используются для парсинга и валидации входящих запросов.
"""

from pydantic import BaseModel, Field


class AddItemRequest(BaseModel):
    """
    Схема запроса на добавление товара в заказ.

    Attributes:
        product_id: Идентификатор товара (должен быть > 0)
        quantity: Количество товара (должно быть > 0)
    """

    product_id: int = Field(..., gt=0)
    quantity: int = Field(..., gt=0)
