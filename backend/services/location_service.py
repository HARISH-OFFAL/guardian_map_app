from pyproj import Transformer
from scipy.spatial import KDTree

transformer = Transformer.from_crs(
    "EPSG:4326",
    "EPSG:32644",
    always_xy=True
)

def latlon_to_utm(lat, lon):

    x, y = transformer.transform(
        lon,
        lat
    )

    return (x, y)