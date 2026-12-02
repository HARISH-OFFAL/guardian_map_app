from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from schemas.route_schema import RouteRequest
from schemas.location_schema import LocationRequest

from route_engine import find_safest_route_coords
from geocoder import get_coordinates

app = FastAPI(
    title="Guardian Map API"
)

# -------------------- CORS --------------------

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# -------------------- HOME --------------------

@app.get("/")
def home():
    return {
        "message": "Guardian Map API Running"
    }

# -------------------- SEARCH LOCATION --------------------

@app.post("/search-location")
def search_location(request: LocationRequest):

    result = get_coordinates(request.place)

    if result:
        return result

    return {
        "error": "Location not found"
    }

# -------------------- SAFEST ROUTE --------------------

@app.post("/safest-route")
def safest_route(request: RouteRequest):

    return find_safest_route_coords(
        request.start_lat,
        request.start_lon,
        request.end_lat,
        request.end_lon
    )

# -------------------- NEARBY MARKERS --------------------

@app.get("/nearby-markers")
def nearby_markers():

    return {

        "police": [

            {
                "name": "T Nagar Police Station",
                "lat": 13.0410,
                "lon": 80.2340
            },

            {
                "name": "Mambalam Police Station",
                "lat": 13.0348,
                "lon": 80.2270
            }

        ],

        "hospitals": [

            {
                "name": "Apollo Hospital",
                "lat": 13.0385,
                "lon": 80.2450
            },

            {
                "name": "Government Hospital",
                "lat": 13.0308,
                "lon": 80.2208
            }

        ],

        "streetlights": [

            {
                "lat": 13.0365,
                "lon": 80.2385
            },

            {
                "lat": 13.0312,
                "lon": 80.2291
            }

        ]
    }