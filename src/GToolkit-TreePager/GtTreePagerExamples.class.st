Class {
	#name : #GtTreePagerExamples,
	#superclass : #Object,
	#category : #'GToolkit-TreePager-Examples'
}

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> assertTreeFlowBuilderNonSpawnedCallbacks: aBuilderCallbacks equalsPaneCharacters: aPanesCollection [
	| aTitlesCollection |
	aTitlesCollection := aPanesCollection
			collect: [ :anObject | anObject ifNotNil: [ self paneTitleFor: anObject ] ].
	self
		assertTreeFlowBuilderNonSpawnedCallbacks: aBuilderCallbacks
		equalsPaneTitles: aTitlesCollection
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> assertTreeFlowBuilderNonSpawnedCallbacks: aBuilderCallbacks equalsPaneTitles: aTitlesCollection [
	self
		assert: (aBuilderCallbacks collect: #title as: Array)
		equals: aTitlesCollection
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> assertTreeFlowBuilderSpawnedCallbacks: aBuilderCallbacks equalsPaneCharacters: aPanesCollection [
	| aTitlesCollection |
	aTitlesCollection := aPanesCollection
			collect: [ :anArray | 
				anArray
					collect: [ :anObject | anObject ifNotNil: [ self paneTitleFor: anObject ] ] ].
	self
		assertTreeFlowBuilderSpawnedCallbacks: aBuilderCallbacks
		equalsPaneTitles: aTitlesCollection
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> assertTreeFlowBuilderSpawnedCallbacks: aBuilderCallbacks equalsPaneTitles: aTitlesCollection [
	aTitlesCollection
		withIndexDo: [ :eachPaneCollection :eachDepthIndex | 
			eachPaneCollection
				withIndexDo: [ :eachPaneTitle :eachRowIndex | 
					eachPaneTitle
						ifNotNil: [ | someCandidates |
							someCandidates := aBuilderCallbacks
									select: [ :each | (each at: 1) title = eachPaneTitle ].

							self
								assert: someCandidates size = 1
								description: [ someCandidates size isZero
										ifTrue: [ 'Could not find {1} pane title: {2}'
												format: {eachPaneTitle.
														aBuilderCallbacks} ]
										ifFalse: [ 'Too many candidates for {1} pane title: {2}'
												format: {eachPaneTitle.
														aBuilderCallbacks} ] ].
							self assert: (someCandidates anyOne at: 2) equals: eachRowIndex.
							self assert: (someCandidates anyOne at: 3) equals: eachDepthIndex ] ] ]
]

{ #category : #'examples - pager ui' }
GtTreePagerExamples >> basicPagerElement [
	<gtExample>
	| aPagerElement |
	aPagerElement := GtTreePager new.

	^ aPagerElement
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> basicPagerModel [
	<gtExample>
	| aModel |
	aModel := GtTreePagerModel new.

	^ aModel
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> basicPaneModel [
	<gtExample>
	| aModel |
	aModel := GtTreePagerPaneModel new.

	^ aModel
]

{ #category : #'examples - pager ui' }
GtTreePagerExamples >> pagerElementWithFiveColumns [
	<gtExample>
	| aPagerElement aPagerModel |
	aPagerElement := self basicPagerElement.
	aPagerModel := self pagerWithSevenPanesInFiveColumns.
	aPagerElement pagerModel: aPagerModel.

	(aPagerElement childAt: aPagerElement childrenCount) layoutDo: [ :l | l numberOfVisibleColumns: 5 ].

	^ aPagerElement
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithAWithFollowingHPane [
	<gtExample>
	| aPager aPaneA aPaneH |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneA := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	self assert: aPaneA isExpanded.

	aPaneH := self paneModelWithPhlowBuilderFor: $H.
	aPaneA spawnPane: aPaneH.

	self assert: aPaneA followingPanes size equals: 1.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithAllLinkStates [
	"I exemplify a case of panes with all posible link states"

	<gtExample>
	| aPager aPaneA aPaneB aPaneC aPaneD aPaneE aPaneF aPaneG |
	aPager := self basicPagerModel.
	aPager settings numberOfVisibleColumns: 2.
	
	aPaneA := self paneModelWithPhlowBuilderFor: $A.
	aPager paneModel: aPaneA.

	aPaneB := self paneModelWithPhlowBuilderFor: $B.
	aPaneA spawnSiblingPane: aPaneB.
	aPaneB previousLink inactivate.

	aPaneC := self paneModelWithPhlowBuilderFor: $C.
	aPaneA spawnSiblingPane: aPaneC.

	aPaneD := self paneModelWithPhlowBuilderFor: $D.
	aPaneA spawnSiblingPane: aPaneD.
	aPaneD previousLink collapse.

	aPaneE := self paneModelWithPhlowBuilderFor: $E.
	aPaneA spawnSiblingPane: aPaneE.
	aPaneE previousLink remove.

	aPaneC previousLink activate.

	aPaneF := self paneModelWithPhlowBuilderFor: $F.
	aPaneC selectPane: aPaneF.
	aPaneF previousLink inactivate.
	aPaneF previousLink select.

	aPaneG := self paneModelWithPhlowBuilderFor: $G.
	aPaneC selectPane: aPaneG.
	aPaneG previousLink activate.
	aPaneG previousLink select.
	
	self assert: aPaneA isSpawned.
	self assert: aPaneA isActive.
	self assert: aPaneB isSpawned.
	self assert: aPaneB isActive not.
	self assert: aPaneC isSpawned.
	self assert: aPaneC isActive.
	self assert: aPaneD isCollapsed.
	self assert: aPaneD isActive not.
	self assert: aPaneD isCollapsed.
	self assert: aPaneD isActive not.
	self assert: aPaneE isRemoved.
	self assert: aPaneE isActive not.
	self assert: aPaneF isHidden.
	self assert: aPaneF isActive not.
	self assert: aPaneG isSelected.
	self assert: aPaneG isActive.

	^ aPager
]

{ #category : #'as yet unclassified' }
GtTreePagerExamples >> pagerWithBranchCollapseAndScrollTrace [
	"Collapse the upper branch from B1, then navigate one column to the right."

	<gtExample>
	| aPager aPaneA aPaneB1 aPaneC1 aPaneB2 aPaneC2 aPaneD2 aSpace aPagerElement aFlow aLayout aBuilder aTrace visiblePaneModels b1Hidden startOffset middleOffset endOffset finalVisiblePanes |
	aPager := self basicPagerModel.
	aPager settings numberOfVisibleColumns: 3.
	aPaneA := (self paneModelWithPhlowBuilderFor: #A) title: 'A'.
	aPaneB1 := (self paneModelWithPhlowBuilderFor: #B1) title: 'B1'.
	aPaneC1 := (self paneModelWithPhlowBuilderFor: #C1) title: 'C1'.
	aPaneB2 := (self paneModelWithPhlowBuilderFor: #B2) title: 'B2'.
	aPaneC2 := (self paneModelWithPhlowBuilderFor: #C2) title: 'C2'.
	aPaneD2 := (self paneModelWithPhlowBuilderFor: #D2) title: 'D2'.
	aPaneA
		spawnSiblingPane: aPaneB1;
		spawnSiblingPane: aPaneB2.
	aPaneB1 spawnPane: aPaneC1.
	aPaneB2 spawnPane: aPaneC2.
	aPaneC2 spawnPane: aPaneD2.
	aPager paneModel: aPaneA.
	aSpace := BlSpace new
			host: BlMockedHost new;
			extent: 800 @ 600;
			time: BlTime simulated;
			yourself.
	aPagerElement := aPager asElement.
	aSpace addChild: aPagerElement.
	aSpace
		pulse;
		pulse.
	aFlow := (aPagerElement query // GtTreePagerFlowPanesElement) anyOne.
	aLayout := aFlow layout.
	visiblePaneModels := [ | somePanes |
		somePanes := OrderedCollection new.
		aFlow
			childrenNodesDo: [ :each | 
				(aFlow boundsInLocal containsRect: each bounds inParent asRectangle)
					ifTrue: [ somePanes add: each paneModel ] ].
		somePanes ].

	aBuilder := GtSequenceDiagramTraceBuilder new
			methods: {GtTreePagerPaneModel >> #collapse.
					GtTreePagerLinkModel >> #state:reason:.
					GtTreePagerFlowPanesElement >> #onGtTreePagerLinkModelStateChanged:.
					BlSpace >> #pulse.
					GtTreePagerFlowPanesElement
						>> #updatePaneAndEdgesDueToLinkModel:oldState:newState:reason:.
					GtTreePagerFlowPanesElement >> #onLayoutDone.
					GtTreePagerFlowPanesElement >> #navigatePhlowBy:.
					GtTreePagerElement >> #onGtTreePagerScrollToColumnWish:.
					BlHorizontalTreeFlowLayout >> #smoothScrollToColumn:in:.
					BlHorizontalTreeFlowLayout >> #horizontalOffset:.
					BlHorizontalTreeFlowLayout >> #basicScrollToColumn:in:};
			captureArguments: true;
			captureResults: false;
			yourself.

	aTrace := [ self assert: (visiblePaneModels value includes: aPaneB1).
		self assert: (visiblePaneModels value includes: aPaneD2) not.
		aBuilder
			recordDuring: [ aPaneB1 collapse.
				aSpace pulse.
				b1Hidden := aFlow
						childNodeForPaneModel: aPaneB1
						ifFound: [ :each | false ]
						ifNone: [ true ].
				startOffset := aFlow computeHorizontalScrollOffset.

				aFlow navigatePhlowBy: 1.
				aSpace pulse.
				aSpace time wait: 80 milliSeconds.
				aSpace pulse.
				middleOffset := aFlow computeHorizontalScrollOffset.
				aSpace time wait: 1 second.
				aSpace pulse.
				endOffset := aFlow computeHorizontalScrollOffset.
				finalVisiblePanes := visiblePaneModels value.
				finalVisiblePanes collect: #title ] ]
			ensure: [ aLayout stopAnimation.
				aPagerElement removeFromParent ].

	self assert: aTrace completed.
	self assert: aPaneB1 isCollapsed.
	self assert: b1Hidden.
	self assert: (startOffset < middleOffset and: [ middleOffset < endOffset ]).
	self assert: aLayout firstVisibleColumn equals: 2.
	self assert: (finalVisiblePanes includes: aPaneD2).
	self
		assert: (aTrace roots collect: [ :each | each method selector ])
		equals: #(collapse pulse navigatePhlowBy: pulse pulse pulse).

	^ aTrace
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCWithFollowingEFHPanes [
	<gtExample>
	| aPager aPaneC aPaneH |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC title equals: (self paneTitleFor: $C).
	self assert: aPaneC isExpanded.

	aPaneH := self paneModelWithPhlowBuilderFor: $H.
	aPaneC inactivateLink.
	aPaneC spawnPane: aPaneH.

	self assert: aPaneC followingPanes size equals: 3.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCWithFollowingHFPanes [
	<gtExample>
	| aPager aPaneC aPaneH aLinkH aLinkF |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC isExpanded.

	aPaneH := self paneModelWithPhlowBuilderFor: $H.
	aLinkF := aPaneC followingLinks second.
	self assert: aLinkF title equals: (self paneTitleFor: $F).
	aLinkF activate.
	self assert: aPaneC activeLink equals: aLinkF.
	aPaneC spawnPane: aPaneH.

	aLinkH := aPaneH previousLink.
	self assert: aPaneC followingLinks size equals: 2.
	self assert: aPaneC followingLinks second equals: aLinkH.
	self assert: aLinkH previousPane equals: aPaneC.
	self assert: aLinkH replacedLink equals: aLinkF.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCWithFollowingHFPanes_selected [
	<gtExample>
	| aPager aPaneC aPaneH aLinkH aLinkF |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC isExpanded.

	aPaneH := self paneModelWithPhlowBuilderFor: $H.
	aLinkF := aPaneC followingLinks second.
	self assert: aLinkF title equals: (self paneTitleFor: $F).
	aLinkF activate.
	aLinkF select.
	self assert: aPaneC activeLink equals: aLinkF.
	self assert: aLinkF state equals: GtTreePagerLinkState selected.
	aPaneC spawnPane: aPaneH.

	aLinkH := aPaneH previousLink.
	self assert: aPaneC followingLinks size equals: 2.
	self assert: aPaneC followingLinks second equals: aLinkH.
	self assert: aLinkH previousPane equals: aPaneC.
	self assert: aLinkH replacedLink equals: nil.
	self assert: aLinkF state equals: GtTreePagerLinkState selected.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCWithFollowingHPane [
	<gtExample>
	| aPager aPaneC aPaneH |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC isExpanded.

	aPaneH := self paneModelWithPhlowBuilderFor: $H.
	aPaneC spawnPane: aPaneH.

	self assert: aPaneC followingPanes size equals: 2.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCollapsedCNewlyExpandedFPanes [
	<gtExample>
	| aPager aPaneF |
	aPager := self pagerWithCollapsedFCPanes.
	aPaneF := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $F) ].
	self assert: aPaneF isCollapsed.
	aPaneF expand.
	self assert: aPaneF isExpanded.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCollapsedFCPanes [
	<gtExample>
	| aPager aPaneC |
	aPager := self pagerWithCollapsedFPane.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC isSpawned.
	self assert: aPaneC isExpanded.
	aPaneC collapse.
	self assert: aPaneC isCollapsed.
	self assert: aPaneC isSpawned not.
	self assert: aPaneC isActive not.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCollapsedFCPanes_similarPaneCopy [
	<gtExample>
	| aPager aLinkC aLinkF copyOfPaneC anotherPager copyOfLinkF |
	aPager := self pagerWithCollapsedFCPanes.
	aLinkC := aPager detectLinkModel: [ :each | each title = (self paneTitleFor: $C) ].
	aLinkF := aPager detectLinkModel: [ :each | each title = (self paneTitleFor: $F) ].
	self assert: aLinkC isCollapsed.
	self assert: aLinkF isCollapsed.

	copyOfPaneC := aLinkC similarPaneCopy.
	copyOfLinkF := copyOfPaneC detectLinkModel: [ :each | each title = (self paneTitleFor: $F) ].

	self assert: (aLinkC paneModel == copyOfPaneC) not.
	self assert: (copyOfPaneC isKindOf: GtTreePagerPaneModel).
	self assert: copyOfPaneC withAllFollowingPanes size equals: 4.
	self assert: copyOfPaneC isCollapsed not.
	self assert: copyOfPaneC isSpawned.
	self assert: copyOfPaneC isActive.

	self assert: copyOfLinkF isCollapsed.
	
	anotherPager := self basicPagerModel.
	anotherPager paneModel: copyOfPaneC.

	self assert: copyOfPaneC isCollapsed not.
	self assert: copyOfPaneC isSpawned.
	self assert: copyOfPaneC isActive.

	^ anotherPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithCollapsedFPane [
	<gtExample>
	| aPager aPaneF |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneF := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $F) ].
	self assert: aPaneF isSpawned.
	self assert: aPaneF isExpanded.
	aPaneF collapse.
	self assert: aPaneF isCollapsed.
	self assert: aPaneF isSpawned not.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithDWithFollowingHPane [
	<gtExample>
	| aPager aPaneD aPaneH aPagerAnnouncements aPaneDAnnouncements |
	aPagerAnnouncements := OrderedCollection new.
	aPaneDAnnouncements := OrderedCollection new.
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneD := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $D) ].
	self assert: aPaneD isExpanded.
	
	aPager announcer weak when: Announcement send: #add: to: aPagerAnnouncements.
	aPaneD announcer weak when: Announcement send: #add: to: aPaneDAnnouncements.

	aPaneH := self paneModelWithPhlowBuilderFor: $H.
	aPaneD spawnPane: aPaneH.
	
	self assert: aPagerAnnouncements size equals: 1.
	self assert: aPaneDAnnouncements size equals: 2.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithEActiveLink [
	<gtExample>
	| aPager aPaneC aPagerAnnouncements aPaneCAnnouncements aLinkE aLinkF aLinkEAnnouncements aLinkFAnnouncements |
	aPagerAnnouncements := OrderedCollection new.
	aPaneCAnnouncements := OrderedCollection new.
	aLinkEAnnouncements := OrderedCollection new.
	aLinkFAnnouncements := OrderedCollection new.

	aPager := self pagerWithSevenPanesInFiveColumns.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC isSpawned.
	aLinkE := aPaneC followingLinks detect: [ :each | each title = (self paneTitleFor: $E) ].
	aLinkF := aPaneC followingLinks detect: [ :each | each title = (self paneTitleFor: $F) ].
	self assert: aLinkE isActive not.
	self assert: aLinkF isActive.

	aPager announcer weak
		when: Announcement
		send: #add:
		to: aPagerAnnouncements.
	aPaneC announcer weak
		when: Announcement
		send: #add:
		to: aPaneCAnnouncements.
	aLinkE announcer weak
		when: Announcement
		send: #add:
		to: aLinkEAnnouncements.
	aLinkF announcer weak
		when: Announcement
		send: #add:
		to: aLinkFAnnouncements.

	aLinkE activate.
	self assert: aLinkE isActive.
	self assert: aLinkF isActive not.

	self assert: aPagerAnnouncements size equals: 2.
	self assert: aPaneCAnnouncements size equals: 2.
	self assert: aLinkEAnnouncements size equals: 1.
	self assert: aLinkFAnnouncements size equals: 1.

	^ aPager
]

{ #category : #examples }
GtTreePagerExamples >> pagerWithFivePanesInThreeColumns [
	<gtExample>
	| aPager aPaneD |
	aPager := self pagerWithFourPanesInFourColumns.
	aPager settings numberOfVisibleColumns: 3.
	aPaneD := aPager
			detectPaneModel: [ :each | each title = (self paneTitleFor: $D) ].
	aPaneD spawnPane: (self paneModelWithPhlowBuilderFor: $E).
	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithFourPanesInFourColumns [
	<gtExample>
	| aPager aPaneA aPaneB aPaneC aPaneD |
	aPager := self basicPagerModel.
	aPaneA := self paneModelWithPhlowBuilderFor: $A.
	aPaneB := self paneModelWithPhlowBuilderFor: $B.
	aPaneC := self paneModelWithPhlowBuilderFor: $C.
	aPaneD := self paneModelWithPhlowBuilderFor: $D.

	aPaneA spawnPane: aPaneB.
	aPaneB spawnPane: aPaneC.
	aPaneC spawnPane: aPaneD.
	aPager paneModel: aPaneA.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithHiddenCPaneCollapsedFPane [
	<gtExample>
	| aPager aPaneC |
	aPager := self pagerWithCollapsedFPane.
	aPaneC := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $C) ].
	self assert: aPaneC isSpawned.
	self assert: aPaneC isExpanded.
	self assert: aPaneC isHidden not.
	aPaneC hide.
	self assert: aPaneC isHidden.
	self assert: aPaneC isCollapsed not.
	self assert: aPaneC isSpawned not.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithNewlyExpandedFPane [
	<gtExample>
	| aPager aPaneF |
	aPager := self pagerWithCollapsedFPane.
	aPaneF := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $F) ].
	self assert: aPaneF isCollapsed.
	aPaneF expand.
	self assert: aPaneF isExpanded.

	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithOnePane [
	<gtExample>
	| aPager aPane |
	aPager := self basicPagerModel.
	aPane := self paneModelWithIntegerInspector.
	aPager paneModel: aPane.
	
	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithSevenPanesInFiveColumns [
	<gtExample>
	| aPager aPane |
	aPager := self basicPagerModel.
	aPane := self paneModelWithThreeFollowingLevels.
	aPager paneModel: aPane.
	
	^ aPager
]

{ #category : #'examples - pager' }
GtTreePagerExamples >> pagerWithThreeSpawnedPanes [
	"I exemplify a case of panes with different depth index"

	<gtExample>
	| aPager aPaneA aPaneB aPaneC |
	aPager := self basicPagerModel.
	aPager settings numberOfVisibleColumns: 3.
	aPaneA := self paneModelWithPhlowBuilderFor: $A.
	aPager paneModel: aPaneA.

	aPaneB := self paneModelWithPhlowBuilderFor: $B.
	aPaneA spawnPane: aPaneB.

	aPaneC := self paneModelWithPhlowBuilderFor: $C.
	aPaneB spawnPane: aPaneC.
	
	self assert: aPaneA isSpawned.
	self assert: aPaneA isActive.
	self assert: aPaneB isSpawned.
	self assert: aPaneB isActive.
	self assert: aPaneC isSpawned.
	self assert: aPaneC isActive.

	^ aPager
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneElementWithIndex: anInteger [
	<gtExample>
	^ BrFrame new
		matchParent;
		background: BlTheme default default appBackground;
		addChild: (BrLabel new
				alignCenter;
				beHugeSize;
				aptitude: BrGlamorousLabelAptitude;
				text: anInteger asString;
				constraintsDo: [ :c | 
					c frame horizontal alignCenter.
					c frame vertical alignCenter ])
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithColumnedListInspector [
	<gtExample>
	| aPaneModel |
	aPaneModel := GtTreePagerPaneModel new
			object: BrExamplesShowroom new columnedList.

	self assert: (aPaneModel asElement isKindOf: BlElement).
	self assert: aPaneModel isCollapsed not.

	^ aPaneModel
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithElementIndexOne [
	<gtExample>
	| aToolModel |
	aToolModel := GtTreePagerPaneModel new
			phlowTool: (GtPhlowExplicitTool new stencil: [ self paneElementWithIndex: 1 ]).

	self assert: (aToolModel asElement isKindOf: BlElement).

	^ aToolModel
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithIntegerInspector [
	<gtExample>
	| aToolModel |
	aToolModel := self basicPaneModel object: 108.

	self assert: (aToolModel asElement isKindOf: BlElement).
	self assert: aToolModel isCollapsed not.

	^ aToolModel
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithOneFollowingTool [
	<gtExample>
	| aToolTwo aToolOne |
	aToolOne := self paneModelWithColumnedListInspector.
	aToolTwo := self paneModelWithIntegerInspector.

	aToolOne spawnSiblingPane: aToolTwo.

	self assert: aToolOne followingPanes size equals: 1.
	self assert: aToolOne followingPanes first equals: aToolTwo.
	self assert: aToolTwo previousPane equals: aToolOne.

	^ aToolOne
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithPhlowBuilderFor: anObject [
	<gtExample>
	| aPaneModel |
	aPaneModel := self basicPaneModel.
	aPaneModel object: anObject.

	self assert: aPaneModel phlowTool object equals: anObject.
	self assert: (aPaneModel asElement isKindOf: BlElement).
	self assert: aPaneModel isCollapsed not.

	^ aPaneModel
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithThreeFollowingLevels [
	<gtExample>
	| aPaneA aPaneB aPaneC aPaneD aPaneE aPaneF aPaneG |
	aPaneA := self paneModelWithPhlowBuilderFor: $A.
	aPaneB := self paneModelWithPhlowBuilderFor: $B.
	aPaneC := self paneModelWithPhlowBuilderFor: $C.
	aPaneD := self paneModelWithPhlowBuilderFor: $D.
	aPaneE := self paneModelWithPhlowBuilderFor: $E.
	aPaneF := self paneModelWithPhlowBuilderFor: $F.
	aPaneG := self paneModelWithPhlowBuilderFor: $G.

	aPaneA spawnSiblingPane: aPaneB.
	aPaneB spawnSiblingPane: aPaneC.
	aPaneB spawnSiblingPane: aPaneD.
	aPaneC spawnSiblingPane: aPaneE.
	aPaneC spawnSiblingPane: aPaneF.
	aPaneF spawnSiblingPane: aPaneG.

	self assert: aPaneA followingPanes size equals: 1.
	self assert: aPaneB followingPanes size equals: 2.
	self assert: aPaneC followingPanes size equals: 2.
	self assert: aPaneD followingPanes size equals: 0.
	self assert: aPaneE followingPanes size equals: 0.
	self assert: aPaneF followingPanes size equals: 1.
	self assert: aPaneG followingPanes size equals: 0.

	^ aPaneA
]

{ #category : #'examples - panes' }
GtTreePagerExamples >> paneModelWithTwoFollowingTools [
	<gtExample>
	| aToolTwo aToolOne aToolThree |
	aToolOne := self paneModelWithColumnedListInspector.
	aToolTwo := self paneModelWithIntegerInspector.
	aToolThree := self paneModelWithPhlowBuilderFor: 42 / 108.

	aToolOne spawnSiblingPane: aToolTwo.
	aToolOne spawnSiblingPane: aToolThree.

	self assert: aToolOne followingPanes size equals: 2.
	self assert: aToolOne followingPanes first equals: aToolTwo.
	self assert: aToolTwo previousPane equals: aToolOne.
	self assert: aToolOne followingPanes second equals: aToolThree.
	self assert: aToolThree previousPane equals: aToolOne.

	^ aToolOne
]

{ #category : #private }
GtTreePagerExamples >> paneTitleFor: aCharacter [
	"Answer the title of a pane that inspects the given object.
	The title is defined by the inspector tool, therefore it should not be hard-coded."

	^ aCharacter gtDefaultInspectorTool title
]

{ #category : #'examples - model' }
GtTreePagerExamples >> topPreviousPaneIsPager [
	<gtExample>
	| aPager aPane |
	aPager := self pagerWithSevenPanesInFiveColumns.
	aPane := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $F) ].
	self assert: aPane topPreviousPane equals: aPager.
	aPane := aPager detectPaneModel: [ :each | each title = (self paneTitleFor: $A) ].
	self assert: aPane topPreviousPane equals: aPager.

	^ aPager
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> treeFlowBuilderWithCollapsedFCPanes [
	<gtExample>
	| aPager allSpawnedCallbacks allNonSpawnedCallbacks |
	aPager := self pagerWithCollapsedFCPanes.
	allSpawnedCallbacks := OrderedCollection new.
	allNonSpawnedCallbacks := OrderedCollection new.

	GtTreePagerHorizontalTreeFlowBuilder new
		linkModels: aPager linkModels;
		nonSpawnedLinkModelBlock: [ :aLinkModel | allNonSpawnedCallbacks add: aLinkModel ];
		spawnedLinkModelBlock: [ :aLinkModel :aRowIndex :aDepthIndex :aSpanIndex | 
			allSpawnedCallbacks
				add: {aLinkModel.
						aRowIndex.
						aDepthIndex.
						aSpanIndex} ];
		build.

	self
		assertTreeFlowBuilderSpawnedCallbacks: allSpawnedCallbacks
		equalsPaneCharacters: #(#($A) #($B) #($E $G $D)).
	self
		assertTreeFlowBuilderNonSpawnedCallbacks: allNonSpawnedCallbacks
		equalsPaneCharacters: #($C $F).
	^ allSpawnedCallbacks
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> treeFlowBuilderWithCollapsedFPane [
	<gtExample>
	| aPager allCallbacks allNonSpawnedCallbacks |
	aPager := self pagerWithCollapsedFPane.
	allCallbacks := OrderedCollection new.
	allNonSpawnedCallbacks := OrderedCollection new.

	GtTreePagerHorizontalTreeFlowBuilder new
		linkModels: aPager linkModels;
		nonSpawnedLinkModelBlock: [ :aLinkModel | allNonSpawnedCallbacks add: aLinkModel ];
		spawnedLinkModelBlock: [ :aPaneModel :aRowIndex :aDepthIndex :aSpanIndex | 
			allCallbacks
				add: {aPaneModel.
						aRowIndex.
						aDepthIndex.
						aSpanIndex} ];
		build.

	self
		assertTreeFlowBuilderSpawnedCallbacks: allCallbacks
		equalsPaneCharacters: #(#($A) #($B) #($C $D) #($E $G)).
	self
		assertTreeFlowBuilderNonSpawnedCallbacks: allNonSpawnedCallbacks
		equalsPaneCharacters: #($F).
	^ allCallbacks
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> treeFlowBuilderWithFivePanes [
	<gtExample>
	| aPager allCallbacks allNonSpawnedCallbacks |
	aPager := self pagerWithSevenPanesInFiveColumns.
	allCallbacks := OrderedCollection new.
	allNonSpawnedCallbacks := OrderedCollection new.

	GtTreePagerHorizontalTreeFlowBuilder new
		linkModels: aPager linkModels;
		nonSpawnedLinkModelBlock: [ :aLinkModel | allNonSpawnedCallbacks add: aLinkModel ];
		spawnedLinkModelBlock: [ :aPaneModel :aRowIndex :aDepthIndex :aSpanIndex | 
			allCallbacks
				add: {aPaneModel.
						aRowIndex.
						aDepthIndex.
						aSpanIndex} ];
		build.

	self
		assertTreeFlowBuilderSpawnedCallbacks: allCallbacks
		equalsPaneCharacters: #(#($A) #($B) #($C $D) #($E $F) #($G)).
	self
		assertTreeFlowBuilderNonSpawnedCallbacks: allNonSpawnedCallbacks
		equalsPaneCharacters: #().

	^ allCallbacks
]

{ #category : #'examples - tree flow builder' }
GtTreePagerExamples >> treeFlowBuilderWithHiddenCPaneCollapsedFPane [
	<gtExample>
	| aPager allSpawnedCallbacks allNonSpawnedCallbacks |
	aPager := self pagerWithHiddenCPaneCollapsedFPane.
	allSpawnedCallbacks := OrderedCollection new.
	allNonSpawnedCallbacks := OrderedCollection new.

	GtTreePagerHorizontalTreeFlowBuilder new
		linkModels: aPager linkModels;
		nonSpawnedLinkModelBlock: [ :aLinkModel | allNonSpawnedCallbacks add: aLinkModel ];
		spawnedLinkModelBlock: [ :aLinkModel :aRowIndex :aDepthIndex :aSpanIndex | 
			allSpawnedCallbacks
				add: {aLinkModel.
						aRowIndex.
						aDepthIndex.
						aSpanIndex} ];
		build.

	self
		assertTreeFlowBuilderSpawnedCallbacks: allSpawnedCallbacks
		equalsPaneCharacters: #(#($A) #($B) #($D)).
	self
		assertTreeFlowBuilderNonSpawnedCallbacks: allNonSpawnedCallbacks
		equalsPaneCharacters: #($C $E $F $G).
	^ allSpawnedCallbacks
]
