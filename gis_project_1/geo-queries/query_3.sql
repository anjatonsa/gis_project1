-- Koji su hoteli u blizini autobuskih i metro stanica?

--bez indeksa
select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    b.name as stop_name,
    'bus' as transport_type,
    st_distance(h.geom, b.geom) as distance_meters
from hotels h
cross join bus_stops b
where st_distance(h.geom, b.geom) <= 300  

union all

select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    m.name as stop_name,
    'metro' as transport_type,
    st_distance(h.geom, m.geom) as distance_meters
from hotels h
cross join metro_stations m
where st_distance(h.geom, m.geom) <= 300  
order by distance_meters

--sa indeksom
create index idx_hotels_geom on hotels using gist(geom);
create index idx_bus_stops_geom on bus_stops using gist(geom);
create index idx_metro_stations_geom on metro_stations using gist(geom);

select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    b.name as stop_name,
    'bus' as transport_type,
    st_distance(h.geom, b.geom) as distance_meters
from hotels h
join bus_stops b on st_contains(
    st_buffer(b.geom, 300),  
    h.geom                    
)
union all
select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    m.name as stop_name,
    'metro' as transport_type,
    st_distance(h.geom, m.geom) as distance_meters
from hotels h
join metro_stations m on st_contains(
    st_buffer(m.geom, 300),  -- Buffer zona 300m oko metro stanice
    h.geom
)
order by distance_meters




--merenje vremena izvrsenja
explain analyze
select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    b.name as stop_name,
    'bus' as transport_type,
    st_distance(h.geom, b.geom) as distance_meters
from hotels h
cross join bus_stops b
where st_distance(h.geom, b.geom) <= 300  

union all

select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    m.name as stop_name,
    'metro' as transport_type,
    st_distance(h.geom, m.geom) as distance_meters
from hotels h
cross join metro_stations m
where st_distance(h.geom, m.geom) <= 300  
order by distance_meters

-- execution time: 1177.556 ms
-- planning time: 0.188 ms


explain analyze
select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    b.name as stop_name,
    'bus' as transport_type,
    st_distance(h.geom, b.geom) as distance_meters
from hotels h
join bus_stops b on st_contains(
    st_buffer(b.geom, 300),  
    h.geom                    
)
union all
select 
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    m.name as stop_name,
    'metro' as transport_type,
    st_distance(h.geom, m.geom) as distance_meters
from hotels h
join metro_stations m on st_contains(
    st_buffer(m.geom, 300),  -- Buffer zona 300m oko metro stanice
    h.geom
)
order by distance_meters

-- execution time: 146.261 ms
-- planning time: 0.198 ms

--kreiranje view-a za QGIS

create or replace view q3 as
select 
    row_number() over () as id,
    h.osm_id as hotel_osm_id,
    h.name as hotel_name,
    h.tourism as accommodation_type,
    h.stars,
    b.name as stop_name,
    'bus' as transport_type,
    st_distance(h.geom, b.geom) as distance_meters,
    st_centroid(h.geom) as geom  -- Centroid hotela
from hotels h
join bus_stops b on st_dwithin(h.geom, b.geom, 300)

union all

select 
    row_number() over (order by h.osm_id, m.osm_id) + 
        (select count(*) from hotels h2 
         join bus_stops b2 on st_dwithin(h2.geom, b2.geom, 300)) as id,
    h.osm_id,
    h.name,
    h.tourism,
    h.stars,
    m.name,
    'metro' as transport_type,
    st_distance(h.geom, m.geom),
    st_centroid(h.geom) as geom
from hotels h
join metro_stations m on st_dwithin(h.geom, m.geom, 300);

create or replace view public_transport_buffer_zone as
select 
    row_number() over () as id,
    b.name as stop_name,
    'bus' as transport_type,
    count(distinct h.osm_id) as hotels_in_zone,
    st_buffer(b.geom, 300) as geom  -- Buffer poligon 300m
from bus_stops b
left join hotels h on st_contains(st_buffer(b.geom, 300), st_centroid(h.geom))
group by b.node_id, b.name, b.geom

union all

select 
    row_number() over (order by m.osm_id) + 
        (select count(*) from bus_stops) as id,
    m.name,
    'metro' as transport_type,
    count(distinct h.osm_id),
    st_buffer(m.geom, 300) as geom
from metro_stations m
left join hotels h on st_contains(st_buffer(m.geom, 300), st_centroid(h.geom))
group by m.node_id, m.name, m.geom;