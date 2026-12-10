{# area_profile.profile.indicators_by_small_area を読む。町丁目の人口 (令和2年国勢調査)・面積・最寄り駅からの距離・地価を使う #}

select
    key_code,
    prefecture_code,
    census_population as population,
    area_km2,
    nearest_station_distance_m,
    residential_price_median_yen_per_m2 as residential_price_median
from area_profile.profile.indicators_by_small_area
