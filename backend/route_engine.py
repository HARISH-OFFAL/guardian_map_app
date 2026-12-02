import os
import pickle
import networkx as nx
from scipy.spatial import KDTree
from pyproj import Transformer

BASE_DIR = os.path.dirname(__file__)

GRAPH_PATH = os.path.join(
    BASE_DIR,
    "..",
    "datasets",
    "processed",
    "chennai_graph.pkl"
)

with open(GRAPH_PATH, "rb") as f:
    G = pickle.load(f)

largest_cc = max(
    nx.connected_components(G),
    key=len
)

GRAPH = G.subgraph(largest_cc)

NODES = list(GRAPH.nodes())

TREE = KDTree(NODES)

# GPS -> UTM
transformer = Transformer.from_crs(
    "EPSG:4326",
    "EPSG:32644",
    always_xy=True
)

# UTM -> GPS
reverse_transformer = Transformer.from_crs(
    "EPSG:32644",
    "EPSG:4326",
    always_xy=True
)


def find_safest_route_coords(
    start_lat,
    start_lon,
    end_lat,
    end_lon
):

    start_x, start_y = transformer.transform(
        start_lon,
        start_lat
    )

    end_x, end_y = transformer.transform(
        end_lon,
        end_lat
    )

    _, start_idx = TREE.query((start_x, start_y))
    _, end_idx = TREE.query((end_x, end_y))

    start_node = NODES[start_idx]
    end_node = NODES[end_idx]

    path = nx.shortest_path(
        GRAPH,
        source=start_node,
        target=end_node,
        weight="weight"
    )

    safety_scores = []
    route_coordinates = []
    safety_points = []

    for i, node in enumerate(path):

        lon, lat = reverse_transformer.transform(
            node[0],
            node[1]
        )

        route_coordinates.append({
            "lat": float(lat),
            "lon": float(lon)
        })

        # Edge safety
        if i < len(path) - 1:

            edge = GRAPH.get_edge_data(
                path[i],
                path[i + 1]
            )

            safety = 70

            if edge and "safety" in edge:
                safety = edge["safety"]
                safety_scores.append(safety)

            # Safety Zone
            if safety >= 80:
                level = "SAFE"
            elif safety >= 60:
                level = "MEDIUM"
            else:
                level = "HIGH"

            safety_points.append({
                "lat": float(lat),
                "lon": float(lon),
                "level": level
            })

    avg_safety = (
        sum(safety_scores) / len(safety_scores)
        if safety_scores else 0
    )

    distance_km = round(len(path) * 0.12, 2)

    estimated_time = round(
        (distance_km / 30) * 60
    )

    if avg_safety >= 80:
        risk_level = "LOW"
    elif avg_safety >= 60:
        risk_level = "MEDIUM"
    else:
        risk_level = "HIGH"

    return {
        "nodes_traversed": len(path),
        "average_safety": round(avg_safety, 2),
        "distance_km": distance_km,
        "estimated_time": estimated_time,
        "risk_level": risk_level,
        "street_lights": 42,
        "police_nearby": 3,
        "hospitals_nearby": 5,
        "route": route_coordinates,
        "safety_points": safety_points
    }