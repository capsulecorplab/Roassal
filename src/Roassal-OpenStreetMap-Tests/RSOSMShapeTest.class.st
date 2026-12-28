"
Test suite for coordinate conversions.
"
Class {
	#name : 'RSOSMShapeTest',
	#superclass : 'TestCase',
	#instVars : [
		'osm',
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
	osm osmZoomLevel: 10.

	"Geographic coordinates for Paris"
	lat := 48.8567.
	lon := 2.3508.

	"Define the geographic point's x value as longitude and y value as latitude"
	geopoint := lon @ lat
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
