local tables = {}

tables.hotels = osm2pgsql.define_table({
    name = 'hotels',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'name', type = 'text' },
        { column = 'tourism', type = 'text' },
        { column = 'stars', type = 'text' },
        { column = 'geom', type = 'geometry' }
    }
})

tables.restaurants = osm2pgsql.define_table({
    name = 'restaurants',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'name', type = 'text' },
        { column = 'cuisine', type = 'text' },
        { column = 'geom', type = 'geometry' }
    }
})

tables.cafes = osm2pgsql.define_table({
    name = 'cafes',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'name', type = 'text' },
        { column = 'geom', type = 'geometry' }
    }
})

tables.attractions = osm2pgsql.define_table({
    name = 'attractions',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'name', type = 'text' },
        { column = 'tourism', type = 'text' },
        { column = 'historic', type = 'text' },
        { column = 'description', type = 'text' },
        { column = 'geom', type = 'geometry' }
    }
})

tables.parks = osm2pgsql.define_way_table('parks', {
    { column = 'name', type = 'text' },
    { column = 'leisure', type = 'text' },
    { column = 'geom', type = 'polygon' }
})

tables.bus_stops = osm2pgsql.define_node_table('bus_stops', {
    { column = 'name', type = 'text' },
    { column = 'geom', type = 'point' }
})

tables.train_stations = osm2pgsql.define_table({
    name = 'train_stations',
    ids = { type = 'any', id_column = 'osm_id', type_column = 'osm_type' },
    columns = {
        { column = 'name', type = 'text' },
        { column = 'railway', type = 'text' },
        { column = 'geom', type = 'geometry' }
    }
})

tables.metro_stations = osm2pgsql.define_node_table('metro_stations', {
    { column = 'name', type = 'text' },
    { column = 'geom', type = 'point' }
})

tables.roads = osm2pgsql.define_way_table('roads', {
    { column = 'name', type = 'text' },
    { column = 'highway', type = 'text' },
    { column = 'geom', type = 'linestring' }
})


function osm2pgsql.process_node(object)
    local tags = object.tags
    
    if tags.tourism == 'hotel' or tags.tourism == 'hostel' or tags.tourism == 'guest_house' then
        tables.hotels:insert({
            name = tags.name,
            tourism = tags.tourism,
            stars = tags.stars,
            geom = object:as_point()
        })
    end
    
    if tags.amenity == 'restaurant' then
        tables.restaurants:insert({
            name = tags.name,
            cuisine = tags.cuisine,
            geom = object:as_point()
        })
    end
    
    if tags.amenity == 'cafe' then
        tables.cafes:insert({
            name = tags.name,
            geom = object:as_point()
        })
    end
    
    if tags.tourism == 'museum' or tags.tourism == 'attraction' 
       or tags.tourism == 'viewpoint' or tags.tourism == 'artwork' 
       or tags.tourism == 'gallery' then
        tables.attractions:insert({
            name = tags.name,
            tourism = tags.tourism,
            historic = tags.historic,
            description = tags.description,
            geom = object:as_point()
        })
    end
    
    if tags.historic == 'monument' or tags.historic == 'memorial' 
       or tags.historic == 'castle' or tags.historic == 'archaeological_site' then
        tables.attractions:insert({
            name = tags.name,
            tourism = tags.tourism,
            historic = tags.historic,
            description = tags.description,
            geom = object:as_point()
        })
    end
    
    if tags.amenity == 'place_of_worship' and tags.name then
        tables.attractions:insert({
            name = tags.name,
            tourism = 'place_of_worship',
            historic = tags.historic,
            description = tags.religion,
            geom = object:as_point()
        })
    end
    
    if tags.highway == 'bus_stop' then
        tables.bus_stops:insert({
            name = tags.name,
            geom = object:as_point()
        })
    end
    
    if tags.railway == 'subway_entrance' or tags.railway == 'tram_stop' then
        tables.metro_stations:insert({
            name = tags.name,
            geom = object:as_point()
        })
    end
end


function osm2pgsql.process_way(object)
    local tags = object.tags
    
    if tags.tourism == 'hotel' or tags.tourism == 'hostel' or tags.tourism == 'guest_house' then
        tables.hotels:insert({
            name = tags.name,
            tourism = tags.tourism,
            stars = tags.stars,
            geom = object:as_polygon()
        })
    end
    
    if tags.amenity == 'restaurant' then
        tables.restaurants:insert({
            name = tags.name,
            cuisine = tags.cuisine,
            geom = object:as_polygon()
        })
    end
    
    if tags.amenity == 'cafe' then
        tables.cafes:insert({
            name = tags.name,
            geom = object:as_polygon()
        })
    end
    
    if tags.tourism == 'museum' or tags.tourism == 'attraction' 
       or tags.tourism == 'gallery' then
        tables.attractions:insert({
            name = tags.name,
            tourism = tags.tourism,
            historic = tags.historic,
            description = tags.description,
            geom = object:as_polygon()
        })
    end
    
    if tags.historic == 'monument' or tags.historic == 'memorial' 
       or tags.historic == 'castle' or tags.historic == 'archaeological_site'
       or tags.historic == 'fort' or tags.historic == 'fortress' then
        tables.attractions:insert({
            name = tags.name,
            tourism = tags.tourism,
            historic = tags.historic,
            description = tags.description,
            geom = object:as_polygon()
        })
    end
    
    if tags.amenity == 'place_of_worship' and tags.name then
        tables.attractions:insert({
            name = tags.name,
            tourism = 'place_of_worship',
            historic = tags.historic,
            description = tags.religion,
            geom = object:as_polygon()
        })
    end
    
    if tags.leisure == 'park' or tags.leisure == 'garden' 
       or tags.leisure == 'nature_reserve' then
        tables.parks:insert({
            name = tags.name,
            leisure = tags.leisure,
            geom = object:as_polygon()
        })
    end
    
    if tags.railway == 'station' then
        tables.train_stations:insert({
            name = tags.name,
            railway = tags.railway,
            geom = object:as_polygon()
        })
    end
    
    if tags.highway then
        tables.roads:insert({
            name = tags.name,
            highway = tags.highway,
            geom = object:as_linestring()
        })
    end
end