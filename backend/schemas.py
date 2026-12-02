from pydantic import BaseModel

class RouteRequest(BaseModel):
    start_node_index: int
    end_node_index: int