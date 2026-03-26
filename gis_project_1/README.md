# OSM and PostGIS

Used docker images:
``` bash
# Pulling the Docker image for osm2pgsql library
 docker pull iboates/osm2pgsql:latest

# Pulling the Docker image for osmium tool
docker pull stefda/osmium-tool
```

Running the project:
```bash
docker-compose up

# Osmium tool usage
 #Defining the path where data is stored locally   
 $PathGP1 = ...

 #extracting Lisabon data by a bounding box   
 docker run -it -v "$PathGP1/data:/wkd" stefda/osmium-tool osmium extract --bbox=-9.25,38.65,-9.00,38.85 -o /wkd/lisabon.osm.pbf /wkd/portugal.osm.pbf

# Pushing extracted and filtered data to PostGIS
 docker run -it -v "$PathGP1:/wkd"  --network host iboates/osm2pgsql -c --output=flex --style=/wkd/conf/style.lua -d gis_projekat1 -U user -W -H 127.0.0.1 -P 5432 /wkd/data/lisabon.osm.pbf
```
