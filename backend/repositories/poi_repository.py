"""
POI Repository – PostGIS nearest-neighbour queries for Points of Interest.
Services call this; it never leaks DB logic upward.
"""
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import text
from backend.core.enums import POICategory


class POIRepository:
    def __init__(self, session: AsyncSession):
        self.session = session

    async def find_nearest(
        self,
        lat: float,
        lng: float,
        category: POICategory,
        radius_m: int = 2000,
        limit: int = 1,
    ) -> list[dict]:
        """
        Uses PostGIS ST_DWithin + ST_Distance for efficient KNN lookup.
        Returns list of {name, distance_m, lat, lng}.
        """
        sql = text("""
            SELECT
                name,
                ST_Distance(
                    geom::geography,
                    ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography
                ) AS distance_m,
                ST_Y(geom) AS lat,
                ST_X(geom) AS lng
            FROM poi
            WHERE
                category = :category
                AND ST_DWithin(
                    geom::geography,
                    ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography,
                    :radius_m
                )
            ORDER BY distance_m ASC
            LIMIT :limit
        """)
        result = await self.session.execute(
            sql,
            {"lat": lat, "lng": lng, "category": category.value,
             "radius_m": radius_m, "limit": limit},
        )
        return [dict(row._mapping) for row in result]
