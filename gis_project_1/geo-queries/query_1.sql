-- Koji restorani se nalaze u pešačkim zonama? 

--bez indeksa
select 
    r.name AS restaurant_name,
    r.cuisine,
    road.name AS road_name,
    road.highway AS road_type,
    ST_Distance(r.geom, road.geom) AS distance_meters
from restaurants r
cross join roads road
where road.highway IN ('pedestrian', 'footway', 'living_street')
  and ST_Distance(r.geom, road.geom) < 10  
  and r.name is not null
order by  distance_meters

--sa indeksom
create index idx_restaurants_geom on restaurants using GIST(geom);
create index idx_roads_geom on roads using GIST(geom);

select 
    r.name as restaurant_name,
    r.cuisine,
    road.name as road_name,
    road.highway as road_type,
    ST_Distance(r.geom, road.geom) as distance_meters
from restaurants r
cross join roads road
where road.highway IN ('pedestrian', 'footway', 'living_street')
  and ST_DWithin(r.geom, road.geom, 10) 
  and r.name is not null
order by distance_meters


--merenje vremena izvrsenja

explain analyze 
select 
    r.name AS restaurant_name,
    r.cuisine,
    road.name AS road_name,
    road.highway AS road_type,
    ST_Distance(r.geom, road.geom) AS distance_meters
from restaurants r
cross join roads road
where road.highway IN ('pedestrian', 'footway', 'living_street')
  and ST_Distance(r.geom, road.geom) < 10  
  and r.name is not null
order by  distance_meters


-- execution time: 17373.158 ms
-- planning time: 0.173 ms

explain analyze 
select 
    r.name as restaurant_name,
    r.cuisine,
    road.name as road_name,
    road.highway as road_type,
    ST_Distance(r.geom, road.geom) as distance_meters
from restaurants r
cross join roads road
where road.highway IN ('pedestrian', 'footway', 'living_street')
  and ST_DWithin(r.geom, road.geom, 10) 
  and r.name is not null
order by distance_meters

-- execution time: 222.451 ms
-- planning time: 1.409 ms



--kreiranje view-a za QGIS

-- VIEW za prikaz restorana u pešačkim zonama
create or replace view q1 as
select 
    row_number() over () as id,  
    r.osm_id,
    r.name as restaurant_name,
    r.cuisine,
    road.name as pedestrian_area_name,
    road.highway as zone_type,
    ST_Distance(r.geom, road.geom) as distance_meters,
    r.geom,
    ST_MakeLine(
        ST_Centroid(r.geom), 
        ST_ClosestPoint(road.geom, r.geom)
    ) as connection_line
from restaurants r
cross join roads road
where road.highway IN ('pedestrian', 'footway', 'living_street')
  and ST_DWithin(r.geom, road.geom, 10) 
  and r.name is not null;

create or replace view pedestrian_areas as
select 
    row_number() over () as id,
    way_id,
    name,
    highway,
    geom
from roads
where highway in ('pedestrian', 'footway', 'living_street');