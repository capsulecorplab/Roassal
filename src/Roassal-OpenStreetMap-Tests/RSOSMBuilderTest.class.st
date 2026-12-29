Class {
	#name : 'RSOSMBuilderTest',
	#superclass : 'RSTest',
	#category : 'Roassal-OpenStreetMap-Tests',
	#package : 'Roassal-OpenStreetMap-Tests'
}

{ #category : 'tests' }
RSOSMBuilderTest >> testOpen [
	| b window |
	b := RSOSMBuilder new.
	window := b open.
	self assert: window isDisplayed.
	window delete.
]

{ #category : 'tests' }
RSOSMBuilderTest >> testRenderIn [
	| b |
	b := RSOSMBuilder new.
	b build.
	b canvas createMorph drawOnMockCanvas
]
