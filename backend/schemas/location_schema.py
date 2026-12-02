from pydantic import BaseModel

class LocationRequest(BaseModel):
    place: str