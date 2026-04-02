"""
Модели данных SQLAlchemy.
Описывают структуру таблиц базы данных и связи между ними.
"""

from sqlalchemy import TIMESTAMP, Column, ForeignKey, Integer, Numeric, Text, func
from sqlalchemy.orm import relationship

from app.db import Base


class Category(Base):
    """
    Модель категории товара.

    Поддерживает иерархическую структуру (дерево) через self-referential foreign key.
    """

    __tablename__ = "categories"

    id = Column(Integer, primary_key=True)
    name = Column(Text, nullable=False)
    parent_id = Column(Integer, ForeignKey("categories.id"))


class Product(Base):
    """
    Модель товара (номенклатура).

    Содержит информацию о товаре: название, цена, остаток на складе,
    а также связь с категорией.
    """

    __tablename__ = "products"

    id = Column(Integer, primary_key=True)
    name = Column(Text, nullable=False)
    price = Column(Numeric, nullable=False)
    stock = Column(Integer, nullable=False)
    category_id = Column(Integer, ForeignKey("categories.id"))


class Client(Base):
    """
    Модель клиента.

    Хранит информацию о покупателях: название и адрес.
    """

    __tablename__ = "clients"

    id = Column(Integer, primary_key=True)
    name = Column(Text, nullable=False)
    address = Column(Text)


class Order(Base):
    """
    Модель заказа.

    Содержит информацию о заказе: клиент, дата создания.
    Связана с позициями заказа (OrderItem) через relationship.
    """

    __tablename__ = "orders"

    id = Column(Integer, primary_key=True)
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=False)
    created_at = Column(TIMESTAMP, server_default=func.now())
    items = relationship("OrderItem", back_populates="order")


class OrderItem(Base):
    """
    Модель позиции заказа.

    Хранит информацию о конкретном товаре в заказе:
    количество и цену на момент заказа.
    Использует составной первичный ключ (order_id, product_id).
    """

    __tablename__ = "order_items"

    order_id = Column(Integer, ForeignKey("orders.id"), primary_key=True)
    product_id = Column(Integer, ForeignKey("products.id"), primary_key=True)
    quantity = Column(Integer, nullable=False)
    price_at_moment = Column(Numeric, nullable=False)
    order = relationship("Order", back_populates="items")
    product = relationship("Product")
