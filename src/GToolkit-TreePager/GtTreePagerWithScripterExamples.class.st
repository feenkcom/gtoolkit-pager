Class {
	#name : #GtTreePagerWithScripterExamples,
	#superclass : #Object,
	#instVars : [
		'semaphore'
	],
	#category : #'GToolkit-TreePager-Examples'
}

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> closePageWithPendingFuture [
	<gtExample>
	<after: #signalSemaphor>
	<return: #BlScripter>
	| scripter paneModel paneElement childElement toolElement eventHandler future futureStarted futureScheduled futureResult hasEventHandler |
	scripter := self pagerWithFourPanesInFourColumns.

	futureResult := nil.
	futureStarted := false.
	futureScheduled := false.
	semaphore := Semaphore new.

	future := [ futureStarted := true.
		semaphore wait.
		true ] asAsyncFuture.
	paneModel := scripter model detectPaneModel: [ :eachPane | eachPane title = (self paneTitleFor: $B)].
	paneElement := (scripter element query // GtTreePagerPaneElement @ [ :eachElement | eachElement paneModel = paneModel ]) anyOne.
	childElement := (paneElement query // GtPhlowCompositeViewElementId) anyOne.

	childElement
		withAsyncFutureDo: [ :anElementFuture | 
			anElementFuture
				shouldFireScheduledEvent: true;
				whenSuccess: [ :anElement :aFutureResult | futureResult := aFutureResult ];
				whenPending: [ :anElement :anInitialValue | futureResult := anInitialValue ];
				whenError: [ :anElement :anError | futureResult := anError ] ].

	paneElement
		when: BrAsyncElementFutureScheduledEvent
		do: [ futureScheduled := true ].

	scripter do
		action: [ childElement asyncFuture future: future ];
		playNoPulse.

	[ 20 milliSeconds wait.
	futureStarted and: [ futureScheduled ] ] whileFalse: [ scripter pulse ].

	toolElement := paneElement toolElement.
	hasEventHandler := toolElement eventDispatcher hasEventHandlerSuchThat: [ :eachEventHandler | 
		| result |
		result := eachEventHandler class = BrAsyncElementFutureScheduledEventHandler.
		result ifTrue: [ eventHandler := eachEventHandler ].
		result ].
	self assert: hasEventHandler.
	scripter userData at: #pendingFuturePromises put: eventHandler pendingFuturePromises.
	self assert: eventHandler pendingFuturePromises size equals: 1.

	scripter doStep: [ :s | s action: [ :anElement | paneModel removeFromPreviousPane ] ].

	self assert: eventHandler pendingFuturePromises size equals: 0.
	
	"because an element was removed from the scene graph, an update is not scheduled, therefore
	whenError: block is not executed, it is expected and actually quite nice"
	self assert: futureResult isNil.
	semaphore signal.

	^ scripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithFivePanesInThreeColumns_closeCWithScroll [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC aPaneD aPaneE aPaneBElement aPanesElement originalTime startX intermediateX |
	aPager := GtTreePagerExamples new pagerWithFivePanesInThreeColumns.
	aPaneA := aPager paneModels first.
	aPaneB := aPaneA followingPanes first.
	aPaneC := aPaneB followingPanes first.
	aPaneD := aPaneC followingPanes first.
	aPaneE := aPaneD followingPanes first.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		previewScrollToPane: aPaneC;
		assertVisiblePaneModels: {aPaneC.
				aPaneD.
				aPaneE};
		paneElementForPaneModel: aPaneB do: [ :each | aPaneBElement := each ];
		play.

	aPanesElement := aPaneBElement parent.
	startX := aPaneBElement position x.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	BlCompositionPainter repaintSpace: aScripter space.
	aScripter space clearDirtyAreas.
	aPaneC aboutToRemoveFromPreviousPane.
	aScripter
		pulse;
		pulse.
	self assert: (aPanesElement query // GtTreePagerClosingPaneElement) all isEmpty.
	self assert: aPanesElement layout activeScrollCorrection hasAppliedFrame.
	self assert: (aPaneBElement position x closeTo: startX precision: 0.01).

	aScripter time wait: 80 milliSeconds.
	aScripter pulse.
	intermediateX := aPaneBElement position x.
	self assert: intermediateX > startX.
	self assert: (aPanesElement query // GtTreePagerClosingPaneElement) all isEmpty.

	aScripter time wait: 1 second.
	aScripter pulse.
	self assert: aPaneBElement position x > intermediateX.
	self assert: aPanesElement layout activeScrollCorrection isNil ]
		ensure: [ aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].

	aScripter treePager
		assertNumberOfPaneElements: 2;
		assertVisiblePaneModels: {aPaneA.
				aPaneB};
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		play.
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithFivePanesInThreeColumns_spawnFromC [
	<gtExample>
	| aPager aScripter aPaneB aPaneC aPaneD aPaneE aPaneF aPaneCElement aPaneFElement aPanesElement originalTime startX firstFrameX intermediateX finalX |
	aPager := GtTreePagerExamples new pagerWithFivePanesInThreeColumns.
	aPaneB := aPager
			detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneC := aPaneB followingPanes first.
	aPaneD := aPaneC followingPanes first.
	aPaneE := aPaneD followingPanes first.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		assertNumberOfPaneElements: 5;
		previewScrollToPane: aPaneC;
		assertVisiblePaneModels: {aPaneC.
				aPaneD.
				aPaneE};
		paneElementForPaneModel: aPaneC
			do: [ :anElement | aPaneCElement := anElement ];
		play.

	aPanesElement := aPaneCElement parent.
	startX := aPaneCElement position x.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	aScripter do
		label: 'Spawn F from pane C';
		block: [ aPaneCElement phlow spawnObject: $F ];
		playNoPulse.
	aScripter pulse.
	aPaneF := aPaneC followingPanes first.
	aPaneFElement := ((aPanesElement query // GtTreePagerPaneElement)
			@ [ :each | each paneModel == aPaneF ]) anyOne.
	self assert: aPaneFElement spawnRevealClip isNil.
	firstFrameX := aPaneCElement position x.
	self assert: (firstFrameX closeTo: startX precision: 0.01).
	aScripter pulse.
	self assert: aPanesElement layout activeScrollCorrection isStarted.

	aScripter time wait: 80 milliSeconds.
	aScripter pulse.
	intermediateX := aPaneCElement position x.
	self assert: intermediateX > startX.
	self assert: aPaneFElement spawnRevealClip isNil.

	aScripter time wait: 1 second.
	aScripter pulse.
	finalX := aPaneCElement position x.
	self assert: intermediateX < finalX.
	self assert: aPaneFElement spawnRevealClip isNil ]
		ensure: [ aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].

	aScripter treePager
		assertNumberOfPaneElements: 4;
		assertVisiblePaneModels: {aPaneB.
				aPaneC.
				aPaneF};
		play.
	aScripter userData
		at: #paneCHorizontalPositions
		put: {startX.
				firstFrameX.
				intermediateX.
				finalX}.
	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns [
	<gtExample>
	| aPager aScripter aPaneA aPaneB |
	aPager := GtTreePagerExamples new pagerWithFourPanesInFourColumns.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].

	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.

	aScripter treePager
		assertNumberOfPaneElements: 4;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 3;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 3;
		assertNumberOfSpawnedNormalTriangleLinkElements: 3;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertSpawnedTriangleLinkModel: aPaneB previousLink;
		assertEdgeElementsPositions;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 0.50;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_BCDVisiblePanes [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC |
	aScripter := self pagerWithFourPanesInFourColumns.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].

	aScripter treePager
		assertNumberOfPaneElements: 4;
		assertNumberOfVisiblePanes: 2;
		increaseNumberOfVisibleColumns;
		closeConfigurationDropdownMenu;
		assertNumberOfVisiblePanes: 3;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertEdgeElementsPositions;
		previewScrollToPane: aPaneB;
		assertPaneModel: aPaneB position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 3;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 3;
		assertNumberOfSpawnedNormalTriangleLinkElements: 3;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertSpawnedTriangleLinkModel: aPaneB previousLink;
		assertSpawnedTriangleLinkModel: aPaneC previousLink;
		assertEdgeElementsPositions;
		assertPreviewScrollbarThumbAlignment: 0.23 weight: 0.75;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_collapseC [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC |
	aScripter := self pagerWithFourPanesInFourColumns_BCDVisiblePanes.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].

	aScripter treePager
		hoverPaneModel: aPaneC;
		paneElementForPaneModel: aPaneC
			do: [ :aPaneElement | aScripter userData at: #currentPaneElement put: aPaneElement ];
		openDropdownPaneModel: aPaneC;
		clickDropdownCollapseMenuItem;
		assertNumberOfPaneElements: 3;
		assertNumberOfVisiblePanes: 3;
		flag: 'TODO: We want Pane B to remain in its position (only B and D should be visible)';
		assertPaneModel: (false ifTrue: [ aPaneB ] ifFalse: [ aPaneA ])
			position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 2;
		assertNumberOfCollapsedRectangleLinkElements: 1;
		assertNumberOfCollapsedTriangleLinkElements: 1;
		assertNumberOfSpawnedTriangleLinkElements: 2;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 1;
		assertCollapsedRectangleLinkModel: aPaneC previousLink;
		assertSpawnedTriangleLinkModel: aPaneB previousLink;
		assertEdgeElementsPositions;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_collapseD [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneD |
	aScripter := self pagerWithFourPanesInFourColumns_BCDVisiblePanes.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneD := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $D) ].

	aScripter treePager
		hoverPaneModel: aPaneD;
		openDropdownPaneModel: aPaneD;
		clickDropdownCollapseMenuItem;
		assertNumberOfPaneElements: 3;
		assertNumberOfVisiblePanes: 3;
		flag: 'TODO: We want Pane B to remain in its position (only B and C should be visible)';
		assertPaneModel: (false ifTrue: [ aPaneB ] ifFalse: [ aPaneA ])
			position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 2;
		assertNumberOfCollapsedRectangleLinkElements: 1;
		assertNumberOfCollapsedTriangleLinkElements: 1;
		assertNumberOfSpawnedTriangleLinkElements: 2;
		assertCollapsedRectangleLinkModel: aPaneD previousLink;
		assertEdgeElementsPositions;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_dropdownIcon [
	<gtExample>
	<noTest>
	| aPager aScripter aPaneA aPaneB aPaneC |
	aScripter := self pagerWithFourPanesInFourColumns.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].

	aScripter treePager
		hoverPaneModel: aPaneB;
		assertDropdownButtonIsHiddenInPaneModel: aPaneA;
		assertDropdownButtonIsVisibleInPaneModel: aPaneB;
		assertDropdownButtonHasDefaultIconInPaneModel: aPaneB;
		play.

	aScripter keyDown
		key: BlKeyboardKey primaryLeft;
		play.

	aScripter treePager
		assertDropdownButtonHasCollapseIconInPaneModel: aPaneB;
		play.

	aScripter keyDown
		key: BlKeyboardKey shiftLeft;
		play.

	aScripter treePager
		assertDropdownButtonHasMaximizeIconInPaneModel: aPaneB;
		play.
		
	aScripter keyUp
		key: BlKeyboardKey shiftLeft;
		play.
		
	aScripter treePager
		assertDropdownButtonHasCollapseIconInPaneModel: aPaneB;
		play.
		
	aScripter keyUp
		key: BlKeyboardKey primaryLeft;
		play.
		
	aScripter treePager
		assertDropdownButtonHasDefaultIconInPaneModel: aPaneB;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_expandC [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC |
	aScripter := self pagerWithFourPanesInFourColumns_collapseC.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].

	aScripter treePager
		hoverCollapsedLinkModel: aPaneC previousLink;
		clickCollapsedLinkModel: aPaneC previousLink;
		paneElementForPaneModel: aPaneC
			do: [ :aPaneElement | self assert: (aScripter userData at: #currentPaneElement) == aPaneElement ];
		assertNumberOfPaneElements: 4;
		assertNumberOfVisiblePanes: 3;
		assertPaneModel: aPaneB position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 3;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 3;
		assertNumberOfSpawnedNormalTriangleLinkElements: 3;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertSpawnedTriangleLinkModel: aPaneB previousLink;
		assertSpawnedTriangleLinkModel: aPaneC previousLink;
		assertEdgeElementsPositions;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_hidingOfToolbarElementsDisabled [
	<gtExample>
	^GtTreePagerSettings hidingOfToolbarElementsDisabled: true
		during: 
			[| aPager aScripter aPaneA aPaneD |
			aPager := GtTreePagerExamples new pagerWithFourPanesInFourColumns.
			aPaneA := aPager detectPaneModel: [:each | each title = (self paneTitleFor: $A)].
			aPaneD := aPager detectPaneModel: [:each | each title = (self paneTitleFor: $D)].
			aScripter := (BlScripter new)
						model: aPager;
						element: aPager asElement.
			(aScripter treePager)
				assertNumberOfPaneElements: 4;
				assertTopRightToolbarIsVisibleInPaneModel: aPaneA;
				assertTopRightToolbarIsVisibleInPaneModel: aPaneD;
				play.
			aScripter]
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_hidingOfToolbarElementsEnabled [
	<gtExample>
	^GtTreePagerSettings hidingOfToolbarElementsDisabled: false
		during: 
			[| aPager aScripter aPaneA aPaneD aPaneB |
			aPager := GtTreePagerExamples new pagerWithFourPanesInFourColumns.
			aPaneA := aPager detectPaneModel: [:each | each title = (self paneTitleFor: $A)].
			aPaneD := aPager detectPaneModel: [:each | each title = (self paneTitleFor: $D)].
			aPaneB := aPager detectPaneModel: [:each | each title = (self paneTitleFor: $B)].
			aScripter := (BlScripter new)
						model: aPager;
						element: aPager asElement.
			(aScripter treePager)
				assertNumberOfPaneElements: 4;
				assertTopRightToolbarIsHiddenInPaneModel: aPaneA;
				assertTopRightToolbarIsHiddenInPaneModel: aPaneD;
				assertTopRightToolbarIsHiddenInPaneModel: aPaneB;
				hoverPaneModel: aPaneB;
				assertTopRightToolbarIsVisibleInPaneModel: aPaneB;
				play.
			aScripter]
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_replaceC [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC aPaneD aPaneE |
	aScripter := self pagerWithFourPanesInFourColumns_BCDVisiblePanes.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	aPaneD := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $D) ].

	aScripter treePager
		paneElementForPaneModel: aPaneB
			do: [ :aPaneElement | aScripter userData at: aPaneB put: aPaneElement ];
		paneElementForPaneModel: aPaneC
			do: [ :aPaneElement | aScripter userData at: aPaneC put: aPaneElement ];
		paneElementForPaneModel: aPaneD
			do: [ :aPaneElement | aScripter userData at: aPaneD put: aPaneElement ];
		play.

	GtTreePagerAnimationFeatures
		disableDuring: [ aScripter treePager
				label: 'Spawn from pane B';
				paneElementForPaneModel: aPaneB
					do: [ :aPaneElement | 
						(aPaneElement query // GtPhlowCompositeViewElementId) anyOne phlow
							spawnObject: $E ];
				play ].


	aPaneE := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $E) ].

	aScripter treePager
		clickOnReplacedLinkModel: aPaneE previousLink;
		paneElementForPaneModel: aPaneC
			do: [ :aPaneElement | self assert: (aScripter userData at: aPaneC) == aPaneElement ];
		paneElementForPaneModel: aPaneD
			do: [ :aPaneElement | self assert: (aScripter userData at: aPaneD) == aPaneElement ];
		assertNumberOfPaneElements: 5;
		assertNumberOfVisiblePanes: 4;
		assertPaneModel: aPaneB position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 4;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 4;
		assertNumberOfSpawnedNormalTriangleLinkElements: 4;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertSpawnedTriangleLinkModel: aPaneB previousLink;
		assertSpawnedTriangleLinkModel: aPaneC previousLink;
		assertEdgeElementsPositions;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithFourPanesInFourColumns_spawnFromB [
	<gtExample>
	| aPager aScripter aPaneA aPaneB |
	aScripter := self pagerWithFourPanesInFourColumns_BCDVisiblePanes.
	aPager := aScripter model.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].

	GtTreePagerAnimationFeatures
		disableDuring: [ aScripter inspectorStep
				clickOnBrowseButton;
				onPaneModel: aPaneB;
				play ].

	aScripter treePager
		assertNumberOfPaneElements: 3;
		assertNumberOfVisiblePanes: 3;
		flag: 'TODO: We want Pane B to remain in its position (only B and the newly spawned pane should be visible)';
		assertPaneModel: (false ifTrue: [ aPaneB ] ifFalse: [ aPaneA ])
			position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 2;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 2;
		assertEdgeElementsPositions;
		play.

	^ aScripter
]

{ #category : #'examples - navigation' }
GtTreePagerWithScripterExamples >> pagerWithFourPanes_mouseBackForwardNavigates [
	<gtExample>
	| aScripter aPager panesElement |
	aPager := GtTreePagerExamples new pagerWithFourPanesInFourColumns.
	aScripter := (BlScripter new)
				model: aPager;
				element: aPager asElement.
	aScripter pulse.
	panesElement := aScripter element
				allChildrenBreadthFirstDetect: [:each | each isKindOf: GtTreePagerFlowPanesElement]
				ifFound: [:each | each].
	BlHorizontalTreeFlowLayout disableAnimation.
	
	[self assert: panesElement layout firstVisibleColumn equals: 1.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton forward)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 2.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton forward)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 3.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton forward)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 4.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton forward)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 4.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton back)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 3.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton back)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 2.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton back)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 1.
	BlEvent fireEvent: (BlMouseDownEvent button: BlMouseButton back)
		target: panesElement.
	aScripter pulse.
	self assert: panesElement layout firstVisibleColumn equals: 1]
			ensure: [BlHorizontalTreeFlowLayout enableAnimation].
	^aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane [
	<gtExample>
	| aPager aScripter aPaneA |
	aPager := GtTreePagerExamples new pagerWithOnePane.
	aPaneA := aPager paneModels first.

	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.

	aScripter treePager
		assertNumberOfPaneElements: 1;
		assertNumberOfVisiblePanes: 1;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 0;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 0;
		assertNumberOfSpawnedNormalTriangleLinkElements: 0;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 2.0;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_fireObjectToSelectEvent [
	<gtExample>
	| aPager aScripter aPaneA |
	aScripter := self pagerWithOnePane.
	aPager := aScripter model.
	aPaneA := aPager paneModels first.

	aScripter treePager
		selectObject: (BrFrame new
					matchParent;
					background: Color lightBlue)
			viewName: 'Overview'
			atPaneColumn: 1
			row: 1;
		assertNumberOfPaneElements: 1;
		assertNumberOfVisiblePanes: 1;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 0;
		assertNumberOfCollapsedRectangleLinkElements: 1;
		assertNumberOfCollapsedTriangleLinkElements: 1;
		assertNumberOfSpawnedTriangleLinkElements: 0;
		assertNumberOfSpawnedNormalTriangleLinkElements: 0;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 2.0;
		play.

	aScripter treePager
		clickCollapsedLinkModel: aPaneA followingLinks first;
		assertNumberOfPaneElements: 2;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 1;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 1;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 1.0;
		assertPhlowCompositeSelectedTabName: 'Overview'
			atColumn: 2
			row: 1;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_fireObjectToSpawnEvent [
	<gtExample>
	| aPager aScripter aPaneA |
	aScripter := self pagerWithOnePane.
	aPager := aScripter model.
	aPaneA := aPager paneModels first.

	aScripter treePager
		spawnObject: (BrFrame new
					matchParent;
					background: Color lightBlue)
			viewName: 'Overview'
			atPaneColumn: 1
			row: 1;
		assertNumberOfPaneElements: 2;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 1;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 1;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 1.0;
		assertPhlowCompositeSelectedTabName: 'Overview'
			atColumn: 2
			row: 1;
		play.

	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithOnePane_spawnBWithReveal [
	<gtExample>
	| anExamples aScripter aPager aPaneA aPaneB aPaneAElement aPaneBElement aPanesElement originalTime aPosition bPosition bWidth revealProgress aClipLayer recordedPictures |
	anExamples := GtTreePagerExamples new.
	aPager := anExamples basicPagerModel.
	aPaneA := anExamples paneModelWithPhlowBuilderFor: $A.
	aPager paneModel: aPaneA.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		paneElementForPaneModel: aPaneA do: [ :each | aPaneAElement := each ];
		play.

	aPanesElement := aPaneAElement parent.
	aPosition := aPaneAElement position.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	aScripter do
		label: 'Spawn B from pane A';
		block: [ aPaneAElement phlow spawnObject: $B ];
		playNoPulse.
	aScripter pulse.
	aPaneB := aPaneA followingPanes first.
	aPaneBElement := ((aPanesElement query // GtTreePagerPaneElement)
			@ [ :each | each paneModel == aPaneB ]) anyOne.
	bPosition := aPaneBElement position.
	bWidth := aPaneBElement width.
	self assert: bWidth > 0.
	self assert: aPaneBElement spawnRevealProgress isZero.
	self assert: aPaneAElement position equals: aPosition.

	BlCompositionPainter repaintSpace: aScripter space.
	aScripter space clearDirtyAreas.
	aClipLayer := aPaneBElement compositionLayer layers asArray first.
	self assert: aClipLayer class equals: BlCompositionLeftoverStateLayer.
	recordedPictures := OrderedCollection new.
	aClipLayer pictureLayersDo: [ :each | recordedPictures add: each picture ].
	self assert: recordedPictures notEmpty.

	aScripter pulse.
	aScripter time wait: 40 milliSeconds.
	aScripter pulse.
	self assert: (aScripter space elementsNeedingPaint includes: aPaneBElement) not.
	BlCompositionPainter repaintSpace: aScripter space.
	self assert: aPaneBElement compositionLayer layers asArray first == aClipLayer.
	aClipLayer
		pictureLayersDo: [ :each | self assert: recordedPictures removeFirst == each picture ].
	self assert: recordedPictures isEmpty.

	revealProgress := aPaneBElement spawnRevealProgress.
	self assert: (revealProgress > 0 and: [ revealProgress < 1 ]).
	self
		assert: (aPaneBElement spawnRevealClip right
				closeTo: bWidth * revealProgress
				precision: 0.01).
	self assert: aPaneBElement width equals: bWidth.
	self assert: aPaneBElement position equals: bPosition.
	self assert: aPaneAElement position equals: aPosition.

	aScripter time wait: 1 second.
	aScripter pulse.
	self assert: aPaneBElement spawnRevealProgress equals: 1.0.
	self assert: aPaneBElement spawnRevealClip isNil.
	self assert: aClipLayer state isEmpty.
	self assert: aPaneBElement width equals: bWidth.
	self assert: aPaneBElement position equals: bPosition.
	self assert: aPaneAElement position equals: aPosition.
	self assert: aPanesElement computeHorizontalScrollOffset isZero ]
		ensure: [ aPaneBElement ifNotNil: [ aPaneBElement stopSpawnReveal ].
			aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].

	aScripter treePager
		assertVisiblePaneModels: {aPaneA.
				aPaneB};
		play.
	aScripter userData at: #paneBRevealProgress put: revealProgress.
	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_spawnFilterObject [
	"See https://github.com/feenkcom/gtoolkit/issues/5135"

	<gtExample>
	| aPager aScripter aPaneA |
	aScripter := self pagerWithOnePane.
	aPager := aScripter model.
	aPaneA := aPager paneModels first.

	aScripter treePager
		spawnObject: #asElementDo: gtImplementors
			atPaneColumn: 1
			row: 1;
		assertNumberOfPaneElements: 2;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 1;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 1;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 1.0;
		assertPhlowCompositeSelectedTabName: 'Results'
			atColumn: 2
			row: 1;
		clickPhlowCompositeTabName: 'By Class'
			atColumn: 2
			row: 1;
		assertPhlowCompositeSelectedTabName: 'By Class'
			atColumn: 2
			row: 1;
		spawnObject: #asElementDo: gtImplementors
			atPaneColumn: 1
			row: 1;
		assertPhlowCompositeSelectedTabName: 'By Class'
			atColumn: 2
			row: 1;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_spawnFilterObjectWithByPackageView [
	"See https://github.com/feenkcom/gtoolkit/issues/5135"

	<gtExample>
	| aPager aScripter aPaneA |
	aScripter := self pagerWithOnePane.
	aPager := aScripter model.
	aPaneA := aPager paneModels first.

	aScripter treePager
		spawnObject: #asElementDo: gtImplementors
			viewName: 'By Package'
			atPaneColumn: 1
			row: 1;
		assertNumberOfPaneElements: 2;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 1;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 1;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 1.0;
		assertPhlowCompositeSelectedTabName: 'By Package'
			atColumn: 2
			row: 1;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_spawnFilterObject_spawnThirdPane [
	"See https://github.com/feenkcom/gtoolkit/issues/5136"

	<gtExample>
	<timeLimit: 120000>
	| aPager aScripter aPaneB |
	aScripter := self pagerWithOnePane_spawnFilterObject.
	aPager := aScripter model.
	aPaneB := aPager allFollowingPanes second.

	aScripter treePager
		spawnObject: #asElementDo: gtImplementors
			atPaneColumn: 2
			row: 1;
		assertNumberOfPaneElements: 3;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneB position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 2;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 2;
		assertNumberOfSpawnedNormalTriangleLinkElements: 2;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.284 weight: 0.66;
		assertPhlowCompositeSelectedTabName: 'Results'
			atColumn: 3
			row: 1;
		clickPhlowCompositeTabName: 'By Package'
			atColumn: 3
			row: 1;
		assertPhlowCompositeSelectedTabName: 'By Package'
			atColumn: 3
			row: 1;
		spawnObject: #asElementDo: gtImplementors
			atPaneColumn: 2
			row: 1;
		assertPhlowCompositeSelectedTabName: 'By Package'
			atColumn: 3
			row: 1;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_spawnMethodDefinitionObject [
	<gtExample>
	| aPager aScripter aPaneA |
	aScripter := self pagerWithOnePane.
	aPager := aScripter model.
	aPaneA := aPager paneModels first.

	aScripter treePager
		spawnObject: (GtPhlowColumnedListView >> #asElementDo:) asRingDefinition
			atPaneColumn: 1
			row: 1;
		assertNumberOfPaneElements: 2;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 1;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 1;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 1.0;
		assertPhlowCompositeSelectedTabName: 'Source'
			atColumn: 2
			row: 1;
		clickPhlowCompositeTabName: 'Local versions'
			atColumn: 2
			row: 1;
		assertPhlowCompositeSelectedTabName: 'Local versions'
			atColumn: 2
			row: 1;
		spawnObject: (GtPhlowColumnedListView >> #asElementDo:) asRingDefinition
			atPaneColumn: 1
			row: 1;
		assertPhlowCompositeSelectedTabName: 'Local versions'
			atColumn: 2
			row: 1;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithOnePane_spawnMethodDefinitionObjectWithImplementors [
	<gtExample>
	| aPager aScripter aPaneA |
	aScripter := self pagerWithOnePane.
	aPager := aScripter model.
	aPaneA := aPager paneModels first.

	aScripter treePager
		spawnObject: (GtPhlowColumnedListView >> #asElementDo:) asRingDefinition
			viewName: 'Implementors'
			atPaneColumn: 1
			row: 1;
		assertNumberOfPaneElements: 2;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 1;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 1;
		assertNumberOfSpawnedNormalTriangleLinkElements: 1;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertPreviewScrollbarThumbAlignment: 0.00 weight: 1.0;
		assertPhlowCompositeSelectedTabName: 'Implementors'
			atColumn: 2
			row: 1;
		play.

	^ aScripter
]

{ #category : #'examples - pager' }
GtTreePagerWithScripterExamples >> pagerWithSevenPanesInFiveColumns [
	<gtExample>
	| aPager aScripter aPaneA aPaneB |
	aPager := GtTreePagerExamples new pagerWithSevenPanesInFiveColumns.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	aPaneB := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $B) ].

	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.

	aScripter treePager
		assertNumberOfPaneElements: 7;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertNumberOfEdgeElements: 6;
		assertNumberOfCollapsedRectangleLinkElements: 0;
		assertNumberOfCollapsedTriangleLinkElements: 0;
		assertNumberOfSpawnedTriangleLinkElements: 6;
		assertNumberOfSpawnedNormalTriangleLinkElements: 6;
		assertNumberOfSpawnedSmallTriangleLinkElements: 0;
		assertSpawnedTriangleLinkModel: aPaneB previousLink;
		assertEdgeElementsPositions;
		play.

	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithThreeSpawnedPanes_removeBWithSingleWipe [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC aPaneBElement aPaneCElement aPanesElement bPosition cPosition bWidth cWidth closingPanes closingB closingC originalTime |
	aPager := GtTreePagerExamples new pagerWithThreeSpawnedPanes.
	aPaneA := aPager paneModels first.
	aPaneB := aPaneA followingPanes first.
	aPaneC := aPaneB followingPanes first.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		assertVisiblePaneModels: {aPaneA.
				aPaneB.
				aPaneC};
		paneElementForPaneModel: aPaneB do: [ :each | aPaneBElement := each ];
		paneElementForPaneModel: aPaneC do: [ :each | aPaneCElement := each ];
		play.

	aPanesElement := aPaneBElement parent.
	bPosition := aPaneBElement position.
	cPosition := aPaneCElement position.
	bWidth := aPaneBElement width.
	cWidth := aPaneCElement width.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	BlCompositionPainter repaintSpace: aScripter space.
	aScripter space clearDirtyAreas.
	aPaneB aboutToRemoveFromPreviousPane.
	aScripter
		pulse;
		pulse.

	closingPanes := (aPanesElement query // GtTreePagerClosingPaneElement) result
			asArray sorted: [ :left :right | left position x < right position x ].
	self assert: closingPanes size equals: 2.
	closingB := closingPanes first.
	closingC := closingPanes second.
	self assert: aPaneBElement hasParent not.
	self assert: aPaneCElement hasParent not.
	self assert: closingB position equals: bPosition.
	self assert: closingC position equals: cPosition.
	self assert: closingB closingClip width equals: bWidth.
	self assert: closingC closingClip width equals: cWidth.
	self assert: aPanesElement layout activeScrollCorrection isNil.

	aScripter time wait: 25 milliSeconds.
	aScripter pulse.
	self assert: closingB closingClip width equals: bWidth.
	self assert: (closingC closingClip width between: 1 and: cWidth - 1).

	aScripter time wait: 55 milliSeconds.
	aScripter pulse.
	self assert: closingB hasParent.
	self assert: closingC hasParent.
	self assert: closingC closingClip width isZero.
	self assert: (closingB closingClip width between: 1 and: bWidth - 1).

	aScripter time wait: 1 second.
	aScripter pulse.
	self assert: closingB hasParent not.
	self assert: closingC hasParent not ]
		ensure: [ closingB ifNotNil: [ closingB removeFromParent ].
			closingC ifNotNil: [ closingC removeFromParent ].
			aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].

	aScripter treePager
		assertNumberOfPaneElements: 1;
		assertVisiblePaneModels: {aPaneA};
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		play.
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithThreeSpawnedPanes_removeC [
	<gtExample>
	| aPager aScripter aPaneA aPaneB aPaneC aPaneElement aPanesElement positions aPositionHandler |
	aPager := GtTreePagerExamples new pagerWithThreeSpawnedPanes.
	aPager settings numberOfVisibleColumns: 2.
	aPaneA := aPager paneModels first.
	aPaneB := aPaneA followingPanes first.
	aPaneC := aPaneB followingPanes first.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	positions := OrderedCollection new.
	aPositionHandler := BlEventHandler
			on: BlElementPositionChangedEvent
			do: [ :anEvent | positions add: anEvent currentTarget position x ].

	aScripter treePager
		assertNumberOfPaneElements: 3;
		previewScrollToPane: aPaneB;
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneB position: GtTreePagerConstants cellSpacing;
		paneElementForPaneModel: aPaneB
			do: [ :anElement | 
				aPaneElement := anElement.
				positions add: anElement position x.
				anElement addEventHandler: aPositionHandler ];
		play.

	aPanesElement := (aScripter element query // GtTreePagerFlowPanesElement)
			anyOne.
	[ aScripter treePager
		hoverPaneModel: aPaneC;
		openDropdownPaneModel: aPaneC;
		clickDropdownRemoveMenuItem;
		assertNumberOfPaneElements: 2;
		play.
	aScripter wait
		forCondition: [ aPanesElement layout activeScrollCorrection isNil
					and: [ aPanesElement isLayoutRequested not ] ]
			pulseDuring: 3 seconds;
		play.
	aScripter treePager
		assertNumberOfVisiblePanes: 2;
		assertPaneModel: aPaneA position: GtTreePagerConstants cellSpacing;
		assertPreviewScrollbarThumbAlignment: 0 weight: 1;
		play ] ensure: [ aPaneElement removeEventHandler: aPositionHandler ].

	self
		assert: (positions
				anySatisfy: [ :each | each > positions first and: [ each < positions last ] ])
		description: 'Pane B should move through an intermediate horizontal position'.
	aScripter userData at: #paneBHorizontalPositions put: positions asArray.
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithThreeSpawnedPanes_removeCMidAnimation [
	"Close C and pause the simulated clock while its wipe is still visible."

	<gtExample>
	| aPager aScripter aPaneB aPaneC aPaneBElement aPaneCElement aPanesElement aClosingElement aClosingPosition firstWidth bPosition originalTime |
	aPager := GtTreePagerExamples new pagerWithThreeSpawnedPanes.
	aPager settings numberOfVisibleColumns: 3.
	aPaneB := aPager paneModels first followingPanes first.
	aPaneC := aPaneB followingPanes first.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		paneElementForPaneModel: aPaneB do: [ :each | aPaneBElement := each ];
		paneElementForPaneModel: aPaneC do: [ :each | aPaneCElement := each ];
		play.

	aPanesElement := aPaneCElement parent.
	aClosingPosition := aPaneCElement position.
	bPosition := aPaneBElement position.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	BlCompositionPainter repaintSpace: aScripter space.
	aScripter space clearDirtyAreas.
	aPaneC aboutToRemoveFromPreviousPane.
	aScripter
		pulse;
		pulse.
	aClosingElement := (aPanesElement query // GtTreePagerClosingPaneElement)
			anyOne.
	self assert: aPaneCElement hasParent not.
	self assert: aPanesElement layout activeScrollCorrection isNil.
	firstWidth := aClosingElement closingClip width.
	self assert: firstWidth equals: aPaneCElement width.
	self assert: aClosingElement position equals: aClosingPosition.
	self assert: aPaneBElement position equals: bPosition.

	aScripter time wait: 40 milliSeconds.
	aScripter pulse.
	self assert: (aClosingElement closingClip width between: 1 and: firstWidth - 1).
	self assert: aClosingElement position equals: aClosingPosition.
	self assert: aPaneBElement position equals: bPosition ]
		ifCurtailed: [ aPanesElement stopPaneRemovalTransition.
			aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithThreeSpawnedPanes_removeCWithAnimation [
	<gtExample>
	| aScripter aPanesElement aClosingElement |
	aScripter := self pagerWithThreeSpawnedPanes_removeCMidAnimation.
	aPanesElement := (aScripter element query // GtTreePagerFlowPanesElement)
			anyOne.
	aClosingElement := (aPanesElement query // GtTreePagerClosingPaneElement)
			anyOne.
	[ aScripter time wait: 1 second.
	aScripter pulse.
	self assert: aClosingElement hasParent not ]
		ensure: [ aPanesElement stopPaneRemovalTransition.
			aPanesElement layout stopAnimation.
			aScripter space time: BlTime real ].
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithTwoBranches [
	<gtExample>
	| anExamples aPager aScripter aPaneA aPaneB1 aPaneC1 aPaneB2 aPaneC2 |
	anExamples := GtTreePagerExamples new.
	aPager := anExamples basicPagerModel.
	aPager settings numberOfVisibleColumns: 3.
	aPaneA := anExamples paneModelWithPhlowBuilderFor: #A.
	aPaneB1 := anExamples paneModelWithPhlowBuilderFor: #B1.
	aPaneC1 := anExamples paneModelWithPhlowBuilderFor: #C1.
	aPaneB2 := anExamples paneModelWithPhlowBuilderFor: #B2.
	aPaneC2 := anExamples paneModelWithPhlowBuilderFor: #C2.
	aPaneA
		spawnSiblingPane: aPaneB1;
		spawnSiblingPane: aPaneB2.
	aPaneB1 spawnPane: aPaneC1.
	aPaneB2 spawnPane: aPaneC2.
	aPager paneModel: aPaneA.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		assertNumberOfVisiblePanes: 5;
		play.
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithTwoBranches_removeB1MidAnimation [
	"Close B1 and pause while B2 and C2 are expanding into the freed row."

	<gtExample>
	| aScripter aPaneA aPaneB1 aPaneC1 aPaneB2 aPaneC2 aPaneAElement aPaneB1Element aPaneC1Element aPaneB2Element aPaneC2Element aPanesElement aBounds survivors previousBounds finalBounds originalTime |
	aScripter := self pagerWithTwoBranches.
	aPaneA := aScripter model paneModels first.
	aPaneB1 := aPaneA followingPanes first.
	aPaneB2 := aPaneA followingPanes second.
	aPaneC1 := aPaneB1 followingPanes first.
	aPaneC2 := aPaneB2 followingPanes first.
	aScripter treePager
		paneElementForPaneModel: aPaneA do: [ :each | aPaneAElement := each ];
		paneElementForPaneModel: aPaneB1 do: [ :each | aPaneB1Element := each ];
		paneElementForPaneModel: aPaneC1 do: [ :each | aPaneC1Element := each ];
		paneElementForPaneModel: aPaneB2 do: [ :each | aPaneB2Element := each ];
		paneElementForPaneModel: aPaneC2 do: [ :each | aPaneC2Element := each ];
		play.

	aPanesElement := aPaneAElement parent.
	aBounds := aPaneAElement bounds inParent asRectangle.
	survivors := {aPaneB2Element.
			aPaneC2Element}.
	previousBounds := survivors
			collect: [ :each | each bounds inParent asRectangle ].
	finalBounds := {aPaneB1Element position
				corner: previousBounds first bottomRight.
			aPaneC1Element position corner: previousBounds second bottomRight}.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	aPaneB1 aboutToRemoveFromPreviousPane.
	aScripter
		pulse;
		pulse.
	self assert: aPaneB1Element hasParent not.
	self assert: aPaneC1Element hasParent not.
	self assert: aPanesElement layout activeScrollCorrection isNil.
	self
		assert: (aPanesElement query // GtTreePagerClosingPaneElement) result isEmpty.
	self assert: aPaneAElement expansionBounds isNil.
	self assert: aPaneAElement bounds inParent asRectangle equals: aBounds.
	survivors
		withIndexDo: [ :each :index | 
			self assert: each bounds inParent asRectangle equals: (finalBounds at: index).
			self assert: each expansionBounds notNil.
			self
				assert: ((each expansionBounds translateBy: each position)
						closeTo: (previousBounds at: index)
						precision: 0.01) ].

	aScripter time wait: 80 milliSeconds.
	aScripter pulse.
	self
		assert: (aPanesElement query // GtTreePagerClosingPaneElement) result isEmpty.
	survivors
		withIndexDo: [ :each :index | 
			| aPrevious aFinal aVisible |
			aPrevious := previousBounds at: index.
			aFinal := finalBounds at: index.
			self assert: each bounds inParent asRectangle equals: aFinal.
			self assert: each expansionBounds notNil.
			aVisible := each expansionBounds translateBy: each position.
			self
				assert: (aVisible top > aFinal top and: [ aVisible top < aPrevious top ]).
			self
				assert: (aVisible height > aPrevious height and: [ aVisible height < aFinal height ]).
			self assert: (aVisible bottom closeTo: aPrevious bottom precision: 0.01) ].

	self assert: aPaneAElement bounds inParent asRectangle equals: aBounds ]
		ifCurtailed: [ aPanesElement stopPaneRemovalTransition.
			aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithTwoBranches_removeB1WithoutWipe [
	<gtExample>
	| aScripter aPaneA aPaneB2 aPaneC2 aPanesElement paneElements finalBounds |
	aScripter := self pagerWithTwoBranches_removeB1MidAnimation.
	aPaneA := aScripter model paneModels first.
	aPaneB2 := aScripter model
			detectPaneModel: [ :each | each phlowTool object = #B2 ].
	aPaneC2 := aPaneB2 followingPanes first.
	aPanesElement := (aScripter element query // GtTreePagerFlowPanesElement)
			anyOne.
	paneElements := OrderedCollection new.
	aPanesElement childrenNodesDo: [ :each | paneElements add: each ].
	finalBounds := paneElements
			collect: [ :each | each bounds inParent asRectangle ].
	[ aScripter time wait: 1 second.
	aScripter pulse.
	self
		assert: (aPanesElement query // GtTreePagerClosingPaneElement) result isEmpty.
	paneElements
		with: finalBounds
		do: [ :each :aRectangle | 
			self assert: each expansionBounds isNil.
			self assert: each bounds inParent asRectangle equals: aRectangle ] ]
		ensure: [ aPanesElement stopPaneRemovalTransition.
			aPanesElement layout stopAnimation.
			aScripter space time: BlTime real ].

	aScripter treePager
		assertNumberOfPaneElements: 3;
		assertVisiblePaneModels: {aPaneA.
				aPaneB2.
				aPaneC2};
		play.
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithTwoPanes_replaceBImmediately [
	<gtExample>
	| anExamples aPager aScripter aPaneA aPaneB aPaneC aPaneAElement aPaneBElement aPaneCElement aPanesElement aPosition bPosition originalTime |
	anExamples := GtTreePagerExamples new.
	aPager := anExamples basicPagerModel.
	aPaneA := anExamples paneModelWithPhlowBuilderFor: $A.
	aPaneB := anExamples paneModelWithPhlowBuilderFor: $B.
	aPager paneModel: aPaneA.
	aPaneA spawnPane: aPaneB.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		paneElementForPaneModel: aPaneA do: [ :each | aPaneAElement := each ];
		paneElementForPaneModel: aPaneB do: [ :each | aPaneBElement := each ];
		play.

	aPanesElement := aPaneAElement parent.
	aPosition := aPaneAElement position.
	bPosition := aPaneBElement position.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	aScripter do
		label: 'Replace pane B with C';
		block: [ aPaneAElement phlow spawnObject: $C ];
		playNoPulse.
	aScripter pulse.
	aPaneC := aPaneA followingPanes first.
	aPaneCElement := ((aPanesElement query // GtTreePagerPaneElement)
			@ [ :each | each paneModel == aPaneC ]) anyOne.
	self assert: aPaneBElement hasParent not.
	self assert: aPaneCElement spawnRevealClip isNil.
	self assert: aPaneCElement position equals: bPosition.
	self assert: aPaneAElement position equals: aPosition.
	self assert: (aPanesElement query // GtTreePagerClosingPaneElement) all isEmpty.
	self assert: aPanesElement layout activeScrollCorrection isNil ]
		ensure: [ aPaneCElement ifNotNil: [ aPaneCElement stopSpawnReveal ].
			aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].

	aScripter treePager
		assertVisiblePaneModels: {aPaneA.
				aPaneC};
		play.
	^ aScripter
]

{ #category : #examples }
GtTreePagerWithScripterExamples >> pagerWithTwoPanes_spawnCWithScroll [
	<gtExample>
	| anExamples aPager aScripter aPaneA aPaneB aPaneC aPaneBElement aPaneCElement aPanesElement originalTime startX intermediateX |
	anExamples := GtTreePagerExamples new.
	aPager := anExamples basicPagerModel.
	aPager settings numberOfVisibleColumns: 2.
	aPaneA := anExamples paneModelWithPhlowBuilderFor: $A.
	aPaneB := anExamples paneModelWithPhlowBuilderFor: $B.
	aPager paneModel: aPaneA.
	aPaneA spawnPane: aPaneB.
	aScripter := BlScripter new
			model: aPager;
			element: aPager asElement.
	aScripter treePager
		assertVisiblePaneModels: {aPaneA.
				aPaneB};
		paneElementForPaneModel: aPaneB do: [ :each | aPaneBElement := each ];
		play.

	aPanesElement := aPaneBElement parent.
	startX := aPaneBElement position x.
	originalTime := aScripter time.
	[ aScripter space time: BlTime simulated.
	aScripter do
		label: 'Spawn C from pane B';
		block: [ aPaneBElement phlow spawnObject: $C ];
		playNoPulse.
	aScripter pulse.
	aPaneC := aPaneB followingPanes first.
	aPaneCElement := ((aPanesElement query // GtTreePagerPaneElement)
			@ [ :each | each paneModel == aPaneC ]) anyOne.
	self assert: aPaneC previousLink replacedLink isNil.
	self assert: aPaneCElement width > 0.
	self assert: aPaneCElement spawnRevealClip isNil.
	self assert: aPanesElement layout activeScrollCorrection hasAppliedFrame.
	self assert: (aPaneBElement position x closeTo: startX precision: 0.01).

	aScripter pulse.
	aScripter time wait: 80 milliSeconds.
	aScripter pulse.
	intermediateX := aPaneBElement position x.
	self assert: intermediateX < startX.
	self assert: aPaneCElement spawnRevealClip isNil.

	aScripter time wait: 1 second.
	aScripter pulse.
	self assert: aPaneBElement position x < intermediateX.
	self assert: aPaneCElement spawnRevealClip isNil ]
		ensure: [ aPaneCElement ifNotNil: [ aPaneCElement stopSpawnReveal ].
			aPanesElement layout stopAnimation.
			aScripter space time: originalTime ].

	aScripter treePager
		assertNumberOfPaneElements: 3;
		assertVisiblePaneModels: {aPaneB.
				aPaneC};
		assertPaneModel: aPaneB position: GtTreePagerConstants cellSpacing;
		play.
	^ aScripter
]

{ #category : #private }
GtTreePagerWithScripterExamples >> paneTitleFor: aCharacter [
	"Answer the title of a pane that inspects the given object.
	The title is defined by the inspector tool, therefore it should not be hard-coded."

	^ aCharacter gtDefaultInspectorTool title
]

{ #category : #support }
GtTreePagerWithScripterExamples >> signalSemaphor [
	semaphore ifNotNil: [ :v | v signal ]
]
