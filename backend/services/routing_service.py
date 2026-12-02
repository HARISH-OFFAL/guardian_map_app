"""
Routing Service – wraps OSMnx / NetworkX to compute safety-weighted routes.
"""
import osmnx as ox
import networkx as nx
from services.safety_service import SafetyScoringService


class RoutingService:
    async def compute_safest_route(
        self,
        origin: tuple[float, float],
        destination: tuple[float, float],
        mode: str = "walk",
    ) -> dict:
        """
        Downloads the street graph around origin→destination,
        applies safety scores as edge weights, then runs Dijkstra.
        """
        # 1. Fetch graph from OpenStreetMap
        G = ox.graph_from_point(origin, dist=2000, network_type=mode)

        # 2. Find nearest graph nodes
        orig_node = ox.nearest_nodes(G, origin[1], origin[0])
        dest_node = ox.nearest_nodes(G, destination[1], destination[0])

        # 3. Apply safety weights (lower risk = lower weight)
        scorer = SafetyScoringService()
        for u, v, data in G.edges(data=True):
            mid_lat = (G.nodes[u]["y"] + G.nodes[v]["y"]) / 2
            mid_lng = (G.nodes[u]["x"] + G.nodes[v]["x"]) / 2
            score = await scorer.compute_score(mid_lat, mid_lng, 100)
            data["safety_weight"] = 101 - score  # invert so safest = smallest weight

        # 4. Shortest path with safety_weight
        path = nx.shortest_path(G, orig_node, dest_node, weight="safety_weight")

        # 5. Build response
        coords = [(G.nodes[n]["y"], G.nodes[n]["x"]) for n in path]
        return {"path": coords, "node_count": len(path)}
