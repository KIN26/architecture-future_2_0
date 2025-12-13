from settings import Settings
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, status
from redis.asyncio import Redis
from pydantic import BaseModel, field_validator


settings = Settings()
redis_client = Redis(host=settings.REDIS_HOST, port=settings.REDIS_PORT, db=settings.REDIS_DB)

@asynccontextmanager
async def lifespan(_: FastAPI):
    yield
    await redis_client.close()

app = FastAPI(prefix="/api/v1", title="Architecture future 2.0")


class ItemResponse(BaseModel):
    key: str
    value: str

    @field_validator("key", mode="before")
    def validate_key(cls, v):
        return v.decode("utf-8").replace(f"{settings.ITEMS_PREFIX}:", "")



class ItemRequest(BaseModel):
    value: str

class ItemCreateRequest(ItemRequest):
    value: str
    key: str

@app.get("/items", response_model=list[ItemResponse])
async def get_items():
    response = []

    async for key in redis_client.scan_iter(f"{settings.ITEMS_PREFIX}:*"):
        value = await redis_client.get(key)
        response.append(ItemResponse(key=key, value=value))

    return response

@app.get("/items/{key}", response_model=ItemResponse)
async def get_item(key: str):
   item = await redis_client.get(f"{settings.ITEMS_PREFIX}:{key}")

   if item is None:
       raise HTTPException(status_code=404, detail="Item not found")

   return ItemResponse(key=key, value=item)


@app.post("/items", status_code=status.HTTP_204_NO_CONTENT)
async def create_item(item: ItemCreateRequest):
    await redis_client.set(f"{settings.ITEMS_PREFIX}:{item.key}", item.value)


@app.put("/items/{key}", status_code=status.HTTP_204_NO_CONTENT)
async def update_item(key: str, item: ItemRequest):
    item_exists = await redis_client.exists(f"{settings.ITEMS_PREFIX}:{key}")

    if not item_exists:
        raise HTTPException(status_code=404, detail="Item not found")

    await redis_client.set(f"{settings.ITEMS_PREFIX}:{key}", item.value)


@app.delete("/items/{key}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_item(key: str):
    await redis_client.delete(f"{settings.ITEMS_PREFIX}:{key}")
