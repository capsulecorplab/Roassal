"
Test suite for coordinate conversions.
"
Class {
	#name : 'RSOSMShapeTest',
	#superclass : 'RSTest',
	#instVars : [
		'osm',
		'canvas',
		'geopoint'
	],
	#category : 'Roassal-OpenStreetMap-Tests',
	#package : 'Roassal-OpenStreetMap-Tests'
}

{ #category : 'running' }
RSOSMShapeTest >> setUp [
	"Setup RSOSMShape object, zoom level, and geographic point for use in unit tests"

	| lat lon |
	super setUp.

	osm := RSOSMShape new.
	canvas := RSCanvas new.
	canvas addShape: osm.
	canvas extent: 500 @ 500.
	canvas camera scale: 1.
	osm updateOsmZoomLevel.

	"Geographic coordinates for Paris"
	lat := 48.8567.
	lon := 2.3508.

	"Define the geographic point's x value as longitude and y value as latitude"
	geopoint := lon @ lat
]

{ #category : 'tests' }
RSOSMShapeTest >> testEnd [

	osm := RSOSMShape new.
	canvas := RSCanvas new.
	canvas addShape: osm.
	canvas extent: 500 @ 500.
	canvas camera scale: 1.
	osm updateOsmZoomLevel.

	self assert: osm end equals: 64 @ 64
]

{ #category : 'tests' }
RSOSMShapeTest >> testFromGeoPointToPixelPoint [
	"Test basic geopoint to pixel conversion"

	| pixel |
	pixel := osm fromGeoPointToPixelPoint: geopoint.

	self assert: pixel x isInteger.
	self assert: pixel y isInteger
]

{ #category : 'tests' }
RSOSMShapeTest >> testFromPixelPointToGeoPoint [
	"Test that geopoint to pixel conversion yields the inverse of pixel to geopoint"

	| expectedMercator pixel point |
	expectedMercator := geopoint.

	pixel := osm fromGeoPointToPixelPoint: expectedMercator.
	point := osm fromPixelPointToGeoPoint: pixel.

	self assert: point y closeTo: expectedMercator y precision: 1e-3.
	self assert: point x closeTo: expectedMercator x precision: 1e-2
]

{ #category : 'tests' }
RSOSMShapeTest >> testStart [

	self assert: osm start equals: 63 @ 63
]
