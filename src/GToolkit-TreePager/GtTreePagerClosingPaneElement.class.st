"
A frozen picture of a closed tree pager pane. It shrinks out of view after the live pane has been removed from the pager.
"
Class {
	#name : #GtTreePagerClosingPaneElement,
	#superclass : #BlElement,
	#instVars : [
		'picture',
		'clipLayer',
		'clipWidth',
		'frozenLayer'
	],
	#category : #'GToolkit-TreePager-UI'
}

{ #category : #'instance creation' }
GtTreePagerClosingPaneElement class >> fromPane: aPane [
	^ self new initializeFromPane: aPane
]

{ #category : #accessing }
GtTreePagerClosingPaneElement >> clipWidth [
	^ clipWidth
]

{ #category : #'private - animation' }
GtTreePagerClosingPaneElement >> clipWidth: aWidth [
	clipWidth := aWidth.
	clipLayer
		state: (BlCompositionPainterState new
				pushClip: self closingClip offset: 0 @ 0;
				yourself).
	self isAttachedToSceneGraph ifFalse: [ ^ self ].
	(self hasCompositionLayer and: [ self wantsSeparateCompositingLayer ])
		ifFalse: [ ^ self invalidate ].
	self space markNeedsCompositionPaint: self from: self.
	self onRepaintRequested
]

{ #category : #accessing }
GtTreePagerClosingPaneElement >> closingClip [
	^ 0 @ 0 extent: clipWidth @ self height
]

{ #category : #drawing }
GtTreePagerClosingPaneElement >> drawOnSpartaCanvas: aCanvas [
	(clipLayer isNil or: [ clipWidth isZero ]) ifTrue: [ ^ self ].
	aCanvas clip
		by: self closingClip
		during: [ picture playbackOn: aCanvas surfaceCanvas ]
]

{ #category : #initialization }
GtTreePagerClosingPaneElement >> initialize [
	super initialize.
	self beInSeparateCompositionLayer.
	self preventMeAndChildrenMouseEvents.
	self elevation: (BlRelativeElevation elevation: 1)
]

{ #category : #initialization }
GtTreePagerClosingPaneElement >> initializeFromPane: aPane [
	self size: aPane extent.
	self
		constraintsDo: [ :c | 
			c ignoreByLayout.
			c ignored horizontal alignNone.
			c ignored vertical alignNone ].
	self relocate: aPane position.
	clipWidth := aPane width * aPane spawnRevealProgress.

	aPane compositionLayer
		ifNil: [ | aCanvas |
			aCanvas := SkiaCanvas recording: (0 @ 0 extent: aPane extent).
			aPane drawMeWithEffectsOnCanvas: aCanvas.
			picture := aCanvas snapshot ]
		ifNotNil: [ :aLayer | 
			aLayer computeNeedsComposition.
			frozenLayer := aLayer asSkiaLayer withOffset: 0 @ 0 ]
]

{ #category : #drawing }
GtTreePagerClosingPaneElement >> paintOn: aCompositorPainter offset: anOffset [
	clipLayer ifNil: [ ^ self ].
	self wantsSeparateCompositingLayer
		ifFalse: [ ^ super paintOn: aCompositorPainter offset: anOffset ].
	aCompositorPainter stopRecording.
	aCompositorPainter addLayer: clipLayer
]

{ #category : #'private - drawing' }
GtTreePagerClosingPaneElement >> prepareClosingPicture [
	frozenLayer
		ifNotNil: [ | aCanvas |
			aCanvas := SkiaCanvas recording: (0 @ 0 extent: self extent).
			SkiaCompositor uniqueInstance draw: frozenLayer on: aCanvas.
			picture := aCanvas snapshot.
			frozenLayer := nil ].
	clipLayer := BlCompositionLeftoverStateLayer new.
	clipLayer
		addLayer: (BlCompositionPictureLayer new
				picture: picture;
				needsCache: true;
				yourself).
	self clipWidth: clipWidth
]
