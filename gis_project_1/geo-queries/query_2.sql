-- Koje atrakcije se mogu naći u parkovima?

--bez indeksa
select 
    a.name as attraction_name,
    a.tourism,
    a.historic,
    p.name as park_name,
    p.leisure as park_type
from attractions a
cross join parks p
where exists (
    select 1 
    where ST_Distance(a.geom, p.geom) = 0 
       or ST_Distance(
           ST_Centroid(a.geom), 
           ST_Centroid(p.geom)
          ) < ST_MaxDistance(p.geom, p.geom) / 2
);

--sa indeksom
create index idx_attractions_geom on attractions using GIST(geom);
create index idx_parks_geom on parks using GIST(geom);

select 
    a.name as attraction_name,
    a.tourism,
    a.historic,
    p.name AS park_name,
    p.leisure AS park_type
from attractions a
join parks p on ST_Within(a.geom, p.geom)  
    or ST_Intersects(a.geom, p.geom);       



--merenje vremena izvrsenja

explain analyze
select 
    a.name as attraction_name,
    a.tourism,
    a.historic,
    p.name as park_name,
    p.leisure as park_type
from attractions a
cross join parks p
where exists (
    select 1 
    where ST_Distance(a.geom, p.geom) = 0 
       or ST_Distance(
           ST_Centroid(a.geom), 
           ST_Centroid(p.geom)
          ) < ST_MaxDistance(p.geom, p.geom) / 2
);

-- execution time: 46198.329 ms
-- planning time: 0.450 ms

explain analyze
select 
    a.name as attraction_name,
    a.tourism,
    a.historic,
    p.name AS park_name,
    p.leisure AS park_type
from attractions a
join parks p on ST_Within(a.geom, p.geom)  
    or ST_Intersects(a.geom, p.geom);     

-- execution time: 48.729 ms
-- planning time:  2.657 ms


--kreiranje view-a za QGIS

create or replace view q2 as
select 
row_number() over () as id,
    a.osm_id,
    a.osm_type,
    a.name as attraction_name,
    a.tourism,
    a.historic,
    p.name AS park_name,
    p.leisure AS park_type,
    a.geom
from attractions a
join parks p on ST_Within(a.geom, p.geom)  
    or ST_Intersects(a.geom, p.geom);     