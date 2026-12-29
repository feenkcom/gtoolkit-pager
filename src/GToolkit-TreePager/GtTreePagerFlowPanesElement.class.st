Class {
	#name : #GtTreePagerFlowPanesElement,
	#superclass : #GtTreePagerBasicElement,
	#traits : 'TBlHorizontalTreeFlowLayoutScrollable',
	#classTraits : 'TBlHorizontalTreeFlowLayoutScrollable classTrait',
	#instVars : [
		'paneElementsCache',
		'closingPaneAnimation',
		'closingPaneBounds'
	],
	#category : #'GToolkit-TreePager-UI'
}

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> afterLayoutFromScrollOffset: displayedScrollOffset do: aBlock [
	self
		when: BlElementLayoutComputedEvent
		doOnce: [ | offsetChange |
			offsetChange := (self computeHorizontalScrollOffset - displayedScrollOffset)
					abs.
			aBlock
				value: (self hasAppliedScrollCorrection or: [ offsetChange > (BlElement epsilon * 2) ]) ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> animateClosingPaneElements: closingElements [
	| originalClipWidths leftBoundary rightBoundary |
	originalClipWidths := closingElements
			collect: [ :each | each -> each clipWidth ].
	leftBoundary := (closingElements collect: [ :each | each position x ]) min
			max: 0.
	rightBoundary := (originalClipWidths
			collect: [ :each | each key position x + each value ]) max min: self width.
	rightBoundary <= leftBoundary ifTrue: [ ^ self stopPaneRemovalTransition ].
	closingElements do: #prepareClosingPicture.
	self
		animatePaneRemovalFrom: rightBoundary
		to: leftBoundary
		onStep: [ :aBoundary | 
			originalClipWidths
				do: [ :each | 
					| aPane aWidth |
					aPane := each key.
					aPane parent == self
						ifTrue: [ aWidth := (aBoundary - aPane position x max: 0) min: each value.
							aWidth = aPane clipWidth ifFalse: [ aPane clipWidth: aWidth ] ] ] ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> animatePaneExpansionFrom: previousPaneBounds to: currentPaneBounds [
	| startingBounds |
	startingBounds := IdentityDictionary new.
	currentPaneBounds
		keysAndValuesDo: [ :aPane :finalBounds | 
			previousPaneBounds
				at: aPane
				ifPresent: [ :oldBounds | 
					(self canAnimateVerticalExpansionFrom: oldBounds to: finalBounds)
						ifTrue: [ startingBounds
								at: aPane
								put: (oldBounds translateBy: finalBounds origin negated) ] ] ].
	startingBounds ifEmpty: [ ^ self ].
	startingBounds
		keysAndValuesDo: [ :aPane :initialBounds | 
			aPane
				stopSpawnReveal;
				expansionBounds: initialBounds ].

	closingPaneBounds := currentPaneBounds.
	self
		animatePaneRemovalFrom: 0
		to: 1
		onStep: [ :aProgress | 
			startingBounds
				keysAndValuesDo: [ :aPane :initialBounds | 
					aPane parent == self
						ifTrue: [ aPane
								expansionBounds: (initialBounds interpolateTo: aPane boundsInLocal at: aProgress) ] ] ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> animatePaneRemoval: closingElements from: previousPaneBounds [
	| currentPaneBounds |
	currentPaneBounds := self visiblePaneBoundsFor: self children.
	(self visiblePaneBounds: currentPaneBounds differFrom: previousPaneBounds)
		ifTrue: [ self stopPaneRemovalTransition.
			self animatePaneExpansionFrom: previousPaneBounds to: currentPaneBounds ]
		ifFalse: [ (closingElements isEmpty
				or: [ closingElements anySatisfy: [ :each | each parent ~~ self ] ])
				ifTrue: [ self stopPaneRemovalTransition ]
				ifFalse: [ self animateClosingPaneElements: closingElements ] ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> animatePaneRemovalFrom: aStart to: anEnd onStep: aBlock [
	| anAnimation |
	anAnimation := BlNumberTransition new
			from: aStart;
			to: anEnd;
			duration: 300 milliSeconds;
			easing: BlQuinticInterpolator default;
			onStepDo: aBlock;
			onFinishedDo: [ closingPaneAnimation == anAnimation
					ifTrue: [ closingPaneAnimation := nil.
						self stopPaneRemovalTransition ] ];
			yourself.
	closingPaneAnimation := anAnimation.
	self addAnimation: anAnimation
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> canAnimateClosingPane: aPaneElement [
	^ self isAttachedToSceneGraph
		and: [ aPaneElement isVisible
				and: [ aPaneElement width > 0
						and: [ aPaneElement height > 0
								and: [ aPaneElement spawnRevealProgress > 0
										and: [ aPaneElement bounds inParent asRectangle intersects: self boundsInLocal ] ] ] ] ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> canAnimateVerticalExpansionFrom: oldBounds to: finalBounds [
	| aTolerance |
	aTolerance := BlElement epsilon * 2.
	^ finalBounds height > (oldBounds height + aTolerance)
		and: [ (oldBounds left closeTo: finalBounds left precision: aTolerance)
				and: [ (oldBounds right closeTo: finalBounds right precision: aTolerance)
						and: [ (finalBounds expandBy: aTolerance) containsRect: oldBounds ] ] ]
]

{ #category : #'api - children enumeration' }
GtTreePagerFlowPanesElement >> childNodeForPaneModel: aPaneModel ifFound: aFoundBlock ifNone: aNoneBlock [
	^ self children
		detect: [ :eachElement | eachElement graph isNode and: [ eachElement paneModel = aPaneModel ] ]
		ifFound: aFoundBlock
		ifNone: aNoneBlock
]

{ #category : #'api - children enumeration' }
GtTreePagerFlowPanesElement >> childrenNodesAtColumn: aDepth do: aDoBlock [
	self
		childrenNodesSuchThat: [ :eachNodeElement | eachNodeElement constraints horizontalTreeFlow depth = aDepth ]
		do: aDoBlock
]

{ #category : #'api - children enumeration' }
GtTreePagerFlowPanesElement >> childrenNodesDo: aBlock [
	self childrenDo: [ :eachElement | 
		eachElement graph isNode ifTrue: [ 
			aBlock value: eachElement ] ]
]

{ #category : #'api - children enumeration' }
GtTreePagerFlowPanesElement >> childrenNodesLastColumn [
	| maxDepth |
	maxDepth := 0.
	self childrenNodesDo: [ :eachNodeElement | 
		maxDepth := maxDepth max: eachNodeElement constraints horizontalTreeFlow depth ].
	^ maxDepth
]

{ #category : #'api - children enumeration' }
GtTreePagerFlowPanesElement >> childrenNodesSuchThat: aConditionBlock do: aDoBlock [
	self childrenNodesDo: [ :eachNodeElement | 
		(aConditionBlock value: eachNodeElement) ifTrue: [ 
			aDoBlock value: eachNodeElement ] ]
]

{ #category : #initialization }
GtTreePagerFlowPanesElement >> defaultLayout [
	^ BlHorizontalTreeFlowLayout new
		numberOfVisibleColumns: 2;
		firstVisibleColumn: 1;
		horizontalOffset: 0;
		horizontalCellSpacing: GtTreePagerConstants horizontalCellSpacing;
		verticalCellSpacing: GtTreePagerConstants verticalCellSpacing
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> ensureNodeForPaneModel: aPaneModel row: aRowIndex depth: aDepthIndex span: aSpanIndex [
	| anElement |
	anElement := self
			usedOrCachedChildNodeForPaneModel: aPaneModel
			ifFound: [ :theElement | theElement ]
			ifNone: [ self newNodeElementForPaneModel: aPaneModel ].

	anElement
		constraintsDo: [ :c | 
			c horizontalTreeFlow
				row: aRowIndex;
				depth: aDepthIndex;
				span: aSpanIndex ].

	^ anElement
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> hasAppliedScrollCorrection [
	^ self layout activeScrollCorrection
		ifNil: [ false ]
		ifNotNil: [ :aCorrection | aCorrection hasAppliedFrame ]
]

{ #category : #initialization }
GtTreePagerFlowPanesElement >> initialize [
	super initialize.
	self matchParent.

	self addEventHandler: GtTreePagerExplicitlySelectedTabStorageEventHandler new.
	
	self
		when: BlMouseWheelEvent
		do: [ :anEvent | self layoutDo: [ :aLayout | aLayout mouseWheelEvent: anEvent ] ].

	self when: BlMouseDownEvent
		do: [ :anEvent |
			anEvent button = BlMouseButton back
				ifTrue: [ anEvent consumed: true.
					self navigatePhlowBy: -1 ].
			anEvent button = BlMouseButton forward
				ifTrue: [ anEvent consumed: true.
					self navigatePhlowBy: 1 ] ]
]

{ #category : #initialization }
GtTreePagerFlowPanesElement >> navigatePhlowBy: aStep [
	| aTargetColumn |
	aTargetColumn := (self layout firstVisibleColumn + aStep max: 1)
				min: self childrenNodesLastColumn.
	aTargetColumn >= 1
		ifTrue: 
			[self fireEvent: (GtTreePagerScrollToColumnWish new column: aTargetColumn)]
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> newNodeElementForPaneModel: aPaneModel [
	| aPaneElement |
	aPaneElement := GtTreePagerPaneElement new.
	aPaneElement
		contentElementDo: [ :aContentElement | 
			aContentElement
				navigationContext: (GtTreePagerPaneNavigationContext new
						pagerElement: self;
						paneElement: aPaneElement);
				addAptitude: (BrGlamorousWithHorizontalResizerAptitude new
						beRight;
						resizerDo: [ :aResizer | 
							aPaneElement
								addAptitude: (BrLazyStyleCommonAptitude new
										default: [ :aStyle | 
											aStyle
												do: [ :aWidget | 
													aPaneElement hideToolbarElements.
													aResizer visibility: BlVisibility hidden ]
												after: [ :aWidget |  ] ];
										hovered: [ :aStyle | 
											aStyle
												do: [ :aWidget | 
													aPaneElement showToolbarElements.
													aResizer visibility: BlVisibility visible ]
												after: [ :aWidget | 
													aPaneElement hideToolbarElements.
													aResizer visibility: BlVisibility hidden ] ]).

							aResizer
								when: BlDoubleClickEvent
								do: [ :anEvent | 
									self 
										onPaneElement: aPaneElement 
										resizerDoubleClickEvent: anEvent ] ];
						whenResizedDo: [ :anEvent | 
							self onPaneElement: aPaneElement resizedEvent: anEvent ]) ].
	aPaneElement graph
		beNode;
		model: aPaneModel.
	aPaneElement paneModel: aPaneModel.

	^ aPaneElement
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> notifyPagerModelChanged [
	self dispatchEvent: (GtTreePagerModelChanged new pagerModel: self pagerModel)
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onGtTreePagerLinkModelReplacedLinkRemoved: anAnnouncement [
	anAnnouncement linkModel topPreviousPane = self pagerModel ifFalse: [ ^ self ].

	BlTaskAction
		enqueueElement: self
		action: [ self
				updatePaneElementsCacheDueToRemovedReplacedLinkModel: anAnnouncement replacedLink ]
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onGtTreePagerLinkModelStateChanged: anAnnouncement [
	anAnnouncement linkModel topPreviousPane = self pagerModel ifFalse: [ ^ self ].

	BlTaskAction
		enqueueElement: self
		action: [ self
				updatePaneAndEdgesDueToLinkModel: anAnnouncement linkModel
				oldState: anAnnouncement oldState
				newState: anAnnouncement newState
				reason: anAnnouncement reason ]
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onGtTreePagerModelColumnHeightChanged: anAnnouncement [
	self pagerModel settings = anAnnouncement settings ifFalse: [ ^ self ].

	BlTaskAction enqueueElement: self action: [ self updateElementLayoutColumnHeight ]
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onGtTreePagerModelNumberOfVisibleColumnsChanged: anAnnouncement [
	self pagerModel settings = anAnnouncement settings ifFalse: [ ^ self ].

	BlTaskAction enqueueElement: self action: [ self updateElementLayoutNumberOfVisibleColumns ]
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onGtTreePagerPaneModelFollowingPanesChanged: anAnnouncement [
	anAnnouncement paneModel topPreviousPane = self pagerModel ifFalse: [ ^ self ].

	BlTaskAction
		enqueueElement: self
		action: [ self
				updatePaneAndEdgesDueToPaneModel: anAnnouncement paneModel
				addedLinks: anAnnouncement addedFollowingLinks
				removedLinks: anAnnouncement removedFollowingLinks
				reason: anAnnouncement reason ]
]

{ #category : #hooks }
GtTreePagerFlowPanesElement >> onLayoutDone [
	self hasAppliedScrollCorrection
		ifTrue: [ self childrenNodesDo: [ :each | each stopSpawnReveal ].
			self stopPaneRemovalTransition ]
		ifFalse: [ closingPaneAnimation
				ifNotNil: [ (self
						visiblePaneBounds: (self visiblePaneBoundsFor: self children)
						differFrom: closingPaneBounds) ifTrue: [ self stopPaneRemovalTransition ] ] ].
	super onLayoutDone
]

{ #category : #'api - pager model' }
GtTreePagerFlowPanesElement >> onPagerModelChanged [
	super onPagerModelChanged.
	self layout stopAnimation.
	self stopPaneRemovalTransition.
	self notifyPagerModelChanged.
	self updateElement
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onPaneElement: aPaneElement resizedEvent: anEvent [
	| aDepth |
	anEvent consumed: true.
	aPaneElement hFitContent.

	aDepth := aPaneElement constraints horizontalTreeFlow depth.
	
	"Let's keep the last column inside of the parent element bounds."
	((self childrenNodesLastColumn = aDepth) and: [ 
		anEvent originalExtent x < anEvent extent x ]) ifTrue: [
			self scrollToColumn: aDepth ].
	
	anEvent modifiers isPrimaryModifier ifTrue: [ ^ self ].
	
	"Let's resize all panes in the same column"
	self
		childrenNodesAtColumn: aDepth
		do: [ :eachPaneElement | 
			aPaneElement ~= eachPaneElement ifTrue: [ 
				eachPaneElement contentElement hExact: anEvent extent x.
				eachPaneElement hFitContent ] ]
]

{ #category : #'private - event handling' }
GtTreePagerFlowPanesElement >> onPaneElement: aPaneElement resizerDoubleClickEvent: anEvent [
	"I do not understand why I have to call `aPaneElement contentElement hMatchParent`.
	I think the resizer used in `GtTreePagerPaneElement>>#initialize` should handle this case nicely."

	| aDepth |
	anEvent consumed: true.

	aPaneElement hMatchParent.
	aPaneElement contentElement hMatchParent.

	anEvent modifiers isPrimaryModifier ifTrue: [ ^ self ].
	
	"Let's resize all panes in the same column"
	aDepth := aPaneElement constraints horizontalTreeFlow depth.
	self
		childrenNodesAtColumn: aDepth
		do: [ :eachPaneElement | 
			aPaneElement ~= eachPaneElement ifTrue: [
				eachPaneElement hMatchParent.
				eachPaneElement contentElement hMatchParent ] ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> scheduleClosingPaneAnimations: closingElements fromScrollOffset: displayedScrollOffset preservingPaneBounds: previousPaneBounds [
	previousPaneBounds ifNil: [ ^ self ].
	self stopPaneRemovalTransition.
	closingPaneBounds := previousPaneBounds.
	self addChildren: closingElements.
	self
		afterLayoutFromScrollOffset: displayedScrollOffset
		do: [ :isViewportMoving | 
			closingPaneBounds == previousPaneBounds
				ifTrue: [ isViewportMoving
						ifTrue: [ self stopPaneRemovalTransition ]
						ifFalse: [ self animatePaneRemoval: closingElements from: previousPaneBounds ] ] ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> stopPaneRemovalTransition [
	| anAnimation |
	anAnimation := closingPaneAnimation.
	closingPaneAnimation := nil.
	closingPaneBounds := nil.
	anAnimation
		ifNotNil: [ self dequeueTask: anAnimation.
			anAnimation stopIfRunning ].
	self childrenNodesDo: [ :each | each expansionBounds: nil ].
	(self children reject: [ :each | each graph isNode or: [ each graph isEdge ] ])
		do: [ :each | each removeFromParent ]
]

{ #category : #'api - pager model' }
GtTreePagerFlowPanesElement >> subscribeToPagerModel [
	self pagerModel announcer weak
		when: GtTreePagerPaneModelFollowingLinksChanged
			send: #onGtTreePagerPaneModelFollowingPanesChanged:
			to: self;
		when: GtTreePagerLinkModelStateChanged
			send: #onGtTreePagerLinkModelStateChanged:
			to: self;
		when: GtTreePagerModelColumnHeightChanged
			send: #onGtTreePagerModelColumnHeightChanged:
			to: self;
		when: GtTreePagerModelNumberOfVisibleColumnsChanged
			send: #onGtTreePagerModelNumberOfVisibleColumnsChanged:
			to: self;
		when: GtTreePagerLinkModelReplacedLinkRemoved
			send: #onGtTreePagerLinkModelReplacedLinkRemoved:
			to: self
]

{ #category : #accessing }
GtTreePagerFlowPanesElement >> toolSelectionStateHandlerDo: aBlock [
	self pagerModel ifNotNil: [ :aPagerModel | 
			aPagerModel pagerSettings selectionStateHandler ifNotNil: aBlock ]
]

{ #category : #'api - pager model' }
GtTreePagerFlowPanesElement >> unsubscribeFromPagerModel [
	self pagerModel unsubscribe: self
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updateElement [
	self updateElementLayoutNumberOfVisibleColumns.
	self updateElementLayoutColumnHeight.
	self updatePaneAndEdgeElements
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updateElementLayoutColumnHeight [
	self layoutDo: [ :l | l rowCount: self pagerModel settings columnHeight ]
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updateElementLayoutNumberOfVisibleColumns [
	self smoothNumberOfVisibleColumns: self pagerModel settings numberOfVisibleColumns
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updatePaneAndEdgeElements [
	self updatePaneAndEdgeElementsAnimated: false
]

{ #category : #private }
GtTreePagerFlowPanesElement >> updatePaneAndEdgeElementsAnimated: shouldAnimate [
	self updatePaneAndEdgeElementsAnimated: shouldAnimate animateClosing: false
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updatePaneAndEdgeElementsAnimated: shouldAnimate animateClosing: shouldAnimateClosing [
	| spawnedElements edgeElements nonSpawnedElements toRemoveElements closingElements displayedScrollOffset previousPaneBounds |
	spawnedElements := OrderedCollection new.
	nonSpawnedElements := OrderedCollection new.
	closingElements := OrderedCollection new.
	displayedScrollOffset := shouldAnimateClosing
			ifTrue: [ self computeHorizontalScrollOffset ].

	GtTreePagerHorizontalTreeFlowBuilder new
		linkModels: self pagerModel linkModels;
		replacedLinkModelBlock: [ :aLinkModel | 
			self
				usedOrCachedChildNodeForPaneModel: aLinkModel paneModel
				ifFound: [ :aPaneElement | nonSpawnedElements add: aPaneElement ]
				ifNone: [  ] ];
		nonSpawnedLinkModelBlock: [ :aLinkModel | 
			self
				usedOrCachedChildNodeForPaneModel: aLinkModel paneModel
				ifFound: [ :aPaneElement | nonSpawnedElements add: aPaneElement ]
				ifNone: [  ] ];
		spawnedLinkModelBlock: [ :aLinkModel :aRowIndex :aDepthIndex :aSpanIndex | 
			spawnedElements
				add: (self
						ensureNodeForPaneModel: aLinkModel paneModel
						row: aRowIndex
						depth: aDepthIndex
						span: aSpanIndex) ];
		build.

	edgeElements := GtTreePagerPanesEdgesBuilder new
			panesElement: self;
			displayedPaneElements: spawnedElements;
			build.


	toRemoveElements := (self children
			select: [ :each | each graph isNode or: [ each graph isEdge ] ])
			difference: spawnedElements , edgeElements.
	(shouldAnimateClosing
		and: [ toRemoveElements anySatisfy: [ :each | each graph isNode ] ])
		ifTrue: [ previousPaneBounds := self visiblePaneBoundsFor: spawnedElements ].
	(shouldAnimate
		and: [ (toRemoveElements anySatisfy: [ :each | each graph isNode ])
				or: [ spawnedElements anySatisfy: [ :each | each hasParent not ] ] ])
		ifTrue: [ self layout animateScrollCorrectionIn: self ].

	toRemoveElements
		do: [ :eachChild | 
			eachChild graph isNode
				ifTrue: [ (shouldAnimateClosing and: [ self canAnimateClosingPane: eachChild ])
						ifTrue: [ closingElements add: (GtTreePagerClosingPaneElement fromPane: eachChild) ].
					eachChild
						stopSpawnReveal;
						expansionBounds: nil ].
			eachChild removeFromParent.
			(nonSpawnedElements identityIncludes: eachChild)
				ifFalse: [  "Let's notify not-used elements that they are permanently removed."BrWidgetPermanentlyRemovedEvent
						notifyWithAllChildren: eachChild ] ].

	spawnedElements
		do: [ :eachElement | 
			eachElement hasParent
				ifFalse: [  "Let's apply selection state to new pane elements.
			If the model has its own selection state, apply this, otherwise apply a cached one."self
						toolSelectionStateHandlerDo: [ :aHandler | 
							eachElement
								realToolElementDo: [ :aToolElement | 
									| aSelectionStateContext |
									aSelectionStateContext := GtTreePagerPaneSelectionStateContext new
											toolElement: aToolElement;
											columnIndex: eachElement constraints horizontalTreeFlow depth;
											rowIndex: eachElement constraints horizontalTreeFlow row.
									eachElement paneModel
										selectionStateDo: [ :aSelectionState | 
											aSelectionStateContext selectionState: aSelectionState.
											aHandler
												applySelectionState: aSelectionState
												to: aToolElement
												treePaneContext: aSelectionStateContext ]
										ifAbsent: [ aHandler
												applySelectionStateTo: aToolElement
												treePaneContext: aSelectionStateContext ] ] ].

					self addChild: eachElement ] ].	"For some reason I have to add edges later.
	Covered by `GtTreePagerWithScripterExamples>>#pagerWithFourPanesInFourColumns_collapseD`."
	self addChildren: edgeElements.
	self
		scheduleClosingPaneAnimations: closingElements
		fromScrollOffset: displayedScrollOffset
		preservingPaneBounds: previousPaneBounds.

	paneElementsCache := nonSpawnedElements.

	self dispatchEvent: GtTreePagerFlowPaneElementsChanged new
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updatePaneAndEdgesDueToLinkModel: aLinkModel oldState: anOldState newState: aNewState reason: aReason [
	"From the UI interaction perspective:
	- `anOldState isSpawned` and `aNewState isSpawned not` => pane is not displayed,
		the pane could also be hidden, selected, or collapsed. Currently, we display
		'collapsed' rectangles in all those cases, so it is likely the best check to do
	- `anOldState isSpawned` and `aNewState isCollapsed` => pane is collapsed
	- `anOldState isCollapsed` and `aNewState isSpawned` => pane is expanded
		
	Note: We could optimize this part and not update the element if the state change
	does not affect number of displayed elements and edges.
	
	aReason is `GtTreePagerReason` instance."

	| shouldAnimate |
	shouldAnimate := GtTreePagerAnimationFeatures enabled.
	self
		updatePaneAndEdgeElementsAnimated: shouldAnimate
		animateClosing: (shouldAnimate and: [ aReason == GtTreePagerRemoveReason default ])
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updatePaneAndEdgesDueToPaneModel: aPaneModel addedLinks: addedLinks removedLinks: removedLinks reason: aReason [
	"From the UI interaction perspective:
	- `addedLinks size = 1` and `removedLinks size = 0` => select/spawn action
	- `addedLinks size = 1` and `removedLinks size = 1` => select/spawn action 
		with `addedLinks anyOne replacedLink == removedLinks anyOne`
	- `addedLinks size = 0` and `removedLinks size = 1` => remove action.
	Reason is a `GtTreePagerReason` instance."

	| shouldAnimate shouldReveal displayedScrollOffset |
	shouldAnimate := GtTreePagerAnimationFeatures enabled.
	shouldReveal := shouldAnimate
			and: [ aReason == GtTreePagerSpawnReason default
					and: [ removedLinks isEmpty and: [ addedLinks notEmpty ] ] ].
	displayedScrollOffset := shouldReveal
			ifTrue: [ self computeHorizontalScrollOffset ].
	self
		updatePaneAndEdgeElementsAnimated: shouldAnimate
		animateClosing: (shouldAnimate and: [ aReason == GtTreePagerRemoveReason default ]).
	shouldReveal
		ifTrue: [ self
				afterLayoutFromScrollOffset: displayedScrollOffset
				do: [ :isViewportMoving | 
					isViewportMoving
						ifFalse: [ addedLinks
								do: [ :eachLink | 
									self
										childNodeForPaneModel: eachLink paneModel
										ifFound: [ :aPaneElement | aPaneElement animateSpawnReveal ]
										ifNone: [  ] ] ] ] ]
]

{ #category : #'private - updating' }
GtTreePagerFlowPanesElement >> updatePaneElementsCacheDueToRemovedReplacedLinkModel: aLinkModel [
	| somePaneModels |
	paneElementsCache ifNil: [ ^ self ].

	somePaneModels := Array streamContents: [ :aStream | 
		aStream nextPut: aLinkModel paneModel.
		aLinkModel allReplacedLinkModelsDo: [ :eachLinkModel | 
			aStream nextPut: eachLinkModel paneModel ] ].

	paneElementsCache := paneElementsCache reject: [ :eachElement | 
		somePaneModels identityIncludes: eachElement paneModel ]
]

{ #category : #'api - children enumeration' }
GtTreePagerFlowPanesElement >> usedOrCachedChildNodeForPaneModel: aPaneModel ifFound: aFoundBlock ifNone: aNoneBlock [
	^ self
		childNodeForPaneModel: aPaneModel
		ifFound: aFoundBlock
		ifNone: [ paneElementsCache
				ifNotNil: [ :aCollection | 
					aCollection
						detect: [ :eachPaneElement | eachPaneElement paneModel = aPaneModel ]
						ifFound: aFoundBlock
						ifNone: aNoneBlock ]
				ifNil: aNoneBlock ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> visiblePaneBounds: currentPaneBounds differFrom: previousPaneBounds [
	currentPaneBounds size = previousPaneBounds size ifFalse: [ ^ true ].
	^ currentPaneBounds associations
		anySatisfy: [ :each | 
			| previousBounds |
			previousBounds := previousPaneBounds at: each key ifAbsent: [ ^ true ].
			(each value closeTo: previousBounds precision: BlElement epsilon * 2) not ]
]

{ #category : #'private - animation' }
GtTreePagerFlowPanesElement >> visiblePaneBoundsFor: paneElements [
	| paneBounds viewportBounds |
	paneBounds := IdentityDictionary new.
	viewportBounds := self boundsInLocal.
	paneElements
		do: [ :each | 
			(each graph isNode and: [ each parent == self and: [ each isVisible ] ])
				ifTrue: [ | aRectangle |
					aRectangle := each bounds inParent asRectangle.
					(aRectangle intersects: viewportBounds)
						ifTrue: [ paneBounds at: each put: aRectangle copy ] ] ].
	^ paneBounds
]
