"
I am the basic shape that renders the map, based on code of Roassal2 using the API provided by

https://a.tile.openstreetmap.org
"
Class {
	#name : 'RSOSMShape',
	#superclass : 'RSShape',
	#instVars : [
		'tiles',
		'emptyTile',
		'semaphore',
		'osmZoomLevel',
		'ratio',
		'futures',
		'cacheSize',
		'mapProjection',
		'layer'
	],
	#category : 'Roassal-OpenStreetMap',
	#package : 'Roassal-OpenStreetMap'
}

{ #category : 'public' }
RSOSMShape class >> earthR [
	"Earth R in km."

	^ 6378.1370
]

{ #category : 'public' }
RSOSMShape class >> equatorLength [
	"Equator length  in km. self earthR * 2* Float pi"

	^ 40075.016685578485
]

{ #category : 'public' }
RSOSMShape class >> maxLatitude [
	^85.05112877980659
]

{ #category : 'public' }
RSOSMShape class >> minLatitude [
	^-85.05112877980659
]

{ #category : 'adding' }
RSOSMShape >> accept: aVisitor [
	aVisitor visitOSM: self
]

{ #category : 'accessing' }
RSOSMShape >> cacheSize [
	^ cacheSize
]

{ #category : 'accessing' }
RSOSMShape >> cacheSize: aNumber [
	"a cache size for number of tiles"
	cacheSize := aNumber
]

{ #category : 'computing' }
RSOSMShape >> clip: num min: min max: max [

	^ (num max: min) min: max
]

{ #category : 'accessing' }
RSOSMShape >> computeEncompassingRectangle [
	| canvas |
	canvas := self canvas.
	canvas ifNil: [ ^ 0@0 corner: 0@0 ].
	^ canvas visibleRectangle
]

{ #category : 'private' }
RSOSMShape >> computeOsmZoomLevel [
	"The osm zoom level."

	^ (((self pixelLength * self canvas camera scale) ln / 2 ln) rounded max: 0) min: 18
]

{ #category : 'defaults' }
RSOSMShape >> defaultCacheSize [
	^ 100
]

{ #category : 'defaults' }
RSOSMShape >> defaultEmptyTile [
	^ ((StringMorph contents: 'Loading...') center: 127 @ 127)
				imageFormForRectangle: (0 @ 0 extent: 256 @ 256)
]

{ #category : 'API -- tiles' }
RSOSMShape >> defaultTileSize [

	^ 256
]

{ #category : 'accessing' }
RSOSMShape >> emptyTile [
	^ emptyTile
]

{ #category : 'accessing' }
RSOSMShape >> emptyTile: aMorph [
	emptyTile := aMorph
]

{ #category : 'accessing - computed' }
RSOSMShape >> end [
	^ (self fromOurSpaceToTile: self transformedRectangle bottomRight)
]

{ #category : 'accessing' }
RSOSMShape >> equatorLength [
	"Equator length  in km. self earthR * 2* Float pi"
	^ self class equatorLength * self ratio
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromCameraSpaceToOurSpace: aPoint [
	"To convert our boundaries from the camera space into our space (0@0 at center, no zoom)."

	^ self canvas camera fromSpaceToPixel: aPoint
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromGeoPointToPixelPoint: aGeoPoint [
	"Convert a geo point (lon @ lat) into a pixel point, according to the zoom level"

	| lat lon pixelPoint |
	lat := aGeoPoint y.
	lon := aGeoPoint x.
	pixelPoint := 0 @ 0.
	(self sinLatitude: lat) = 1 ifTrue: [ ^ pixelPoint ].
	pixelPoint setX: lon + 180 / 360 setY: 0.5 - ((1 + (self sinLatitude: lat) / (1 - (self sinLatitude: lat))) ln / (4 * Float pi)).
	pixelPoint
		setX: (self clip: pixelPoint x * (self mapSize: osmZoomLevel) min: 0 max: (self mapSize: osmZoomLevel) - 1) asInteger
		setY: (self clip: pixelPoint y * (self mapSize: osmZoomLevel) min: 0 max: (self mapSize: osmZoomLevel) - 1) asInteger.
	^ pixelPoint
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromGeoPointToTilePoint: aGeoPoint [
	"Convert our boundaries from a geopoint (lon @ lat) to tile point in OSM space (as set by the zoom level)"

	| pixelPoint tilePoint |
	pixelPoint := self fromGeoPointToPixelPoint: aGeoPoint.
	tilePoint := self fromPixelPointToTilePoint: pixelPoint.
	^ tilePoint
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromOSMSpaceToOurSpace: aPoint [
	"Convert a point in OSM space (zoom level) into our space."

	| geoPoint "pixelPoint" absCoord cartCoord |
	"pixel point -> geo point"
	geoPoint := self fromPixelPointToGeoPoint: aPoint.

	"convert geo point to abs coords"
	absCoord := AbsoluteCoordinates latitudeInDegrees: geoPoint y longitudeInDegrees: geoPoint x.

	"convert abs coords to cartesian coords"
	cartCoord := mapProjection projLatLonToCart: absCoord.

	"return cartesian coords as point"
	^ cartCoord xInMeters @ cartCoord yInMeters
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromOurSpaceToCameraSpace: aPoint [
	"To convert our boundaries into the camera space."
	| camera |
	camera := self canvas camera.
	^ (camera matrix inverseTransform: aPoint+ (camera originMode gapToCenter: camera) )
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromOurSpaceToTile: aPoint [
	"Convert our boundaries into the osm space (as set by the zoom level)."

	^ ((self fromOurSpaceToCameraSpace: aPoint) + (self equatorLength / 2))
		// (self equatorLength / (2 raisedTo: osmZoomLevel))
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromPixelPointToGeoPoint: aPixelPoint [
	"Convert a pixel point into a geo point (lon @ lat), according to the zoom level"

	| mapSize x y lat lon pi |
	pi := Float pi.
	mapSize := self mapSize: self osmZoomLevel.
	x := (self clip: aPixelPoint x min: 0 max: mapSize - 1) / mapSize - 0.5.
	y := 0.5 - ((self clip: aPixelPoint y min: 0 max: mapSize - 1) / mapSize).
	lat := 90 - (360 * (((0 - y) * 2 * pi) exp arcTan / pi)).
	lon := 360 * x.
	^ lon @ lat
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromPixelPointToTilePoint: aPixelPoint [
	"Convert a pixel point to tile point in OSM space"

	| tilepoint |
	tilepoint := 0 @ 0.
	tilepoint setX: (aPixelPoint x / self defaultTileSize) asInteger setY: (aPixelPoint y / self defaultTileSize) asInteger.
	^ tilepoint
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromTilePointToGeoPoint: aTilePoint [
	"Convert a tile point in OSM space to geopoint (lon @ lat)"

	| pixelPoint geoPoint |
	pixelPoint := self fromTilePointToPixelPoint: aTilePoint.
	geoPoint := self fromPixelPointToGeoPoint: pixelPoint.
	^ geoPoint
]

{ #category : 'accessing - computed' }
RSOSMShape >> fromTilePointToPixelPoint: aTilePoint [
	"Convert a tile point in OSM space to pixel point"

	| pixelpoint |
	pixelpoint := 0 @ 0.
	pixelpoint setX: aTilePoint x * self defaultTileSize setY: aTilePoint y * self defaultTileSize.
	^ pixelpoint
]

{ #category : 'accessing' }
RSOSMShape >> futures [
	^ futures
]

{ #category : 'accessing' }
RSOSMShape >> futures: anObject [

	futures := anObject
]

{ #category : 'initialization' }
RSOSMShape >> initialize [

	super initialize.
	tiles := Dictionary new.
	futures := Dictionary new.
	emptyTile := self defaultEmptyTile.
	semaphore := Semaphore forMutualExclusion.
	self cacheSize: self defaultCacheSize.
	mapProjection := GeoViewMercatorProjection new
]

{ #category : 'private' }
RSOSMShape >> inspectorShadowFor: padding color: aColor [
	"a map does not contains a shadow"
	^ self shouldNotImplement
]

{ #category : 'testing' }
RSOSMShape >> intersects: aRectangle [
	"probably this will change with the RTree"
	^ self shouldNotImplement
]

{ #category : 'computing' }
RSOSMShape >> mapSize: aLevel [

	^ (self defaultTileSize bitShift: aLevel) asInteger
]

{ #category : 'accessing' }
RSOSMShape >> osmZoomLevel [
	^ osmZoomLevel
]

{ #category : 'accessing' }
RSOSMShape >> pixelLength [
	"Pixel length at equator at highest zoom factor. "

	^ self class equatorLength * self ratio / 256
]

{ #category : 'accessing' }
RSOSMShape >> ratio [
	^ ratio ifNil: [ ratio := 1.0 ]
]

{ #category : 'accessing - computed' }
RSOSMShape >> remainderZoom: z [
	"Remainder zoom to apply on the display."

	^ self pixelLength * self canvas camera scale * (256 / 255) asFloat / (2 raisedTo: z)
]

{ #category : 'adding' }
RSOSMShape >> renderOn: aCanvas [
]

{ #category : 'accessing' }
RSOSMShape >> semaphore [
	^ semaphore
]

{ #category : 'computing' }
RSOSMShape >> sinLatitude: aLatitude [

	^ (aLatitude * (Float pi / 180)) sin
]

{ #category : 'accessing - computed' }
RSOSMShape >> start [
	^ self fromOurSpaceToTile: self transformedRectangle topLeft
]

{ #category : 'accessing' }
RSOSMShape >> tiles [
	^ tiles
]

{ #category : 'accessing' }
RSOSMShape >> tiles: aDictionary [
	tiles := aDictionary
]

{ #category : 'accessing - computed' }
RSOSMShape >> transformedRectangle [
	| aPoint |
	aPoint := parent extent.
	^ aPoint / -2.0 extent: aPoint
]

{ #category : 'private' }
RSOSMShape >> updateOsmZoomLevel [
	"Get the osm zoom level. Do something if we need to change the zoom level, like flushing the tile cache."

	osmZoomLevel := self computeOsmZoomLevel
]
