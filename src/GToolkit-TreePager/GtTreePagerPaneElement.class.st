Class {
	#name : #GtTreePagerPaneElement,
	#superclass : #GtTreePagerPaneBasicElement,
	#instVars : [
		'contentElement',
		'followingsElement',
		'maximizerAptitude',
		'contentContainer',
		'dropdownElement',
		'keysEventHandler',
		'topRightToolbar',
		'spawnRevealAnimation',
		'expansionBounds',
		'paneTransitionLayer'
	],
	#category : #'GToolkit-TreePager-UI'
}

{ #category : #animation }
GtTreePagerPaneElement >> animateSpawnReveal [
	| aParent anAnimation |
	spawnRevealAnimation ifNotNil: [ ^ self ].
	aParent := self parent ifNil: [ ^ self ].

	anAnimation := BlNumberTransition new
			from: 0;
			to: 1;
			duration: 300 milliSeconds;
			easing: BlQuinticInterpolator default;
			yourself.
	anAnimation
		onStepDo: [ :each | 
			(spawnRevealAnimation == anAnimation and: [ self parent == aParent ])
				ifTrue: [ self spawnRevealClip
						ifNotNil: [ :aClip | self updatePaneTransitionClip: aClip ] ] ];
		onFinishedDo: [ spawnRevealAnimation == anAnimation ifTrue: [ self finishSpawnReveal ] ].
	spawnRevealAnimation := anAnimation.
	self invalidate.
	self addAnimation: anAnimation
]

{ #category : #accessing }
GtTreePagerPaneElement >> contentElement [
	^ contentElement
]

{ #category : #accessing }
GtTreePagerPaneElement >> contentElementDo: aBlock [
	aBlock value: contentElement
]

{ #category : #initialization }
GtTreePagerPaneElement >> defaultLayout [
	^ BlLinearLayout horizontal
]

{ #category : #drawing }
GtTreePagerPaneElement >> drawMeWithEffectsOnCanvas: aCanvas [
	| aClip |
	aClip := self paneTransitionClip
			ifNil: [ ^ super drawMeWithEffectsOnCanvas: aCanvas ].
	aClip hasPositiveExtent ifFalse: [ ^ self ].

	aCanvas transform
		by: [ :aTransform | aTransform translateBy: self paneTransitionOffset ]
		during: [ aCanvas clip by: aClip during: [ super drawMeWithEffectsOnCanvas: aCanvas ] ]
]

{ #category : #accessing }
GtTreePagerPaneElement >> expansionBounds [
	"Visible expansion rectangle relative to the pane's final layout position."

	^ expansionBounds
]

{ #category : #'private - animation' }
GtTreePagerPaneElement >> expansionBounds: aRectangle [
	expansionBounds = aRectangle ifTrue: [ ^ self ].
	expansionBounds := aRectangle.
	self updatePaneTransitionClip: self paneTransitionClip.
	(aRectangle isNil and: [ spawnRevealAnimation isNil ])
		ifTrue: [ paneTransitionLayer := nil ]
]

{ #category : #'private - animation' }
GtTreePagerPaneElement >> finishSpawnReveal [
	spawnRevealAnimation := nil.
	self updatePaneTransitionClip: self paneTransitionClip.
	expansionBounds ifNil: [ paneTransitionLayer := nil ]
]

{ #category : #'focus requesting' }
GtTreePagerPaneElement >> focusTarget [
	^ contentElement
]

{ #category : #views }
GtTreePagerPaneElement >> gtNavigationContextFor: aView [
	<gtView>
	self navigationContext ifNil: [ ^ aView empty ].

	^ aView forward
		title: 'Navigation context';
		priority: 1.5;
		object: [ self navigationContext ];
		view: #gtNavigationContextsFor:
]

{ #category : #'api - updating' }
GtTreePagerPaneElement >> hideDropdownElement [
	dropdownElement ifNotNil: [ :anElement | anElement visibility: BlVisibility gone ].
]

{ #category : #deprecated }
GtTreePagerPaneElement >> hideMaximizeButton [
	maximizerAptitude hideMaximizeButton
]

{ #category : #deprecated }
GtTreePagerPaneElement >> hideToolbarElements [
	GtTreePagerSettings isHidingOfToolbarElementsDisabled ifTrue: [^self].
	self hideMaximizeButton.
	self hideTopRightElement
]

{ #category : #'api - updating' }
GtTreePagerPaneElement >> hideTopRightElement [
	topRightToolbar ifNotNil: [ :anElement | anElement visibility: BlVisibility gone ].
]

{ #category : #'accessing - ui' }
GtTreePagerPaneElement >> incomingLinkElements [
	^ followingsElement incomingLinkElements
]

{ #category : #initialization }
GtTreePagerPaneElement >> initialize [
	super initialize.
	self beInSeparateCompositionLayer.
	self matchParent.
	self clipChildren: false.
	self
		padding: (BlInsets
				top: GtTreePagerConstants cornerButtonSize y
						- GtTreePagerConstants verticalCellSpacing
				right: 0
				bottom: 0
				left: GtTreePagerConstants cornerButtonSize x // 2
						- GtTreePagerConstants horizontalCellSpacing).

	self initializeContentElement.
	self initializeContentContainerElement.
	self initializeFollowingsElement.
	self addChild: contentContainer.
	self addChild: followingsElement.

	self initializeEventHandlers.
	self
		addAptitude: (BrLayoutResizerAptitude new
				inherit: contentContainer;
				vInherit: followingsElement).

	self states addState: GtPhlowToolDetailState normal
]

{ #category : #initialization }
GtTreePagerPaneElement >> initializeContentContainerElement [
	contentContainer := BrHorizontalPane new
			id: #container;
			clipChildren: false;
			margin: (BlInsets left: 0);
			matchParent;
			addChild: contentElement;
			addChild: (topRightToolbar := self newBasicToolbarElement
						id: #'tree-pager--top-right-toolbar';
						addItem: (dropdownElement := self newDropdownMenuElement));
			addAptitude: (maximizerAptitude := BrGlamorousWithMaximizerAptitude new
						actionButtonDo: [ :aButton | 
							aButton
								id: #'tree-pager--maximize-pane-button';
								icon: BrGlamorousVectorIcons maximize;
								exact: GtTreePagerConstants cornerButtonSize ];
						hideMaximizeButton;
						/ GtTreePagerPaneContentElement;
						preferredBackground: self theme default backdropBackground);
			addAptitude: (BrLayoutResizerAptitude new
					hMatchParentToMatchParent: contentElement;
					vInherit: contentElement)
]

{ #category : #initialization }
GtTreePagerPaneElement >> initializeContentElement [
	contentElement := GtTreePagerPaneContentElement new
			addAptitude: BrGlamorousFocusableShadowAptitude new;
			when: BrMaximizerElementMinimized
				do: [ :anEvent | 
					anEvent currentTarget 
						childWithId: #'tree-pager--maximized-toolbar'
						ifFound: [ :anElement | 
							(anElement parent = anEvent currentTarget)
								ifTrue: [ anElement removeFromParent ] ]
						ifNone: [ "ignore" ].
					
					anEvent currentTarget
						realToolElementDo: [ :aToolElement | 
							aToolElement userData
								at: #previousToolDetailPositionState
								ifPresent: [ :aState | 
									aToolElement states addState: aState.
									aToolElement userData removeKey: #previousToolDetailPositionState ]
								ifAbsent: [  ].
							aToolElement userData
								at: #previousToolDetailState
								ifPresent: [ :aState | 
									aToolElement states addState: aState.
									aToolElement userData removeKey: #previousToolDetailState ]
								ifAbsent: [  ] ].
					anEvent currentTarget requestStyle ];
			when: BrMaximizerElementMaximized
				do: [ :anEvent | 
					anEvent currentTarget addChild: self newMaximizedToolbarElement.
					anEvent currentTarget
						realToolElementDo: [ :aToolElement | 
							aToolElement states
								stateLike: GtPhlowToolDetailPositionState left
								ifFound: [ :aState | 
									aToolElement userData at: #previousToolDetailPositionState put: aState.
									aToolElement states removeState: aState ]
								ifNone: [  ].
							aToolElement states
								stateLike: GtPhlowToolDetailState normal
								ifFound: [ :aState | 
									aToolElement userData at: #previousToolDetailState put: aState.
									aToolElement states removeState: aState ]
								ifNone: [  ] ].
					anEvent currentTarget requestStyle ].
]

{ #category : #initialization }
GtTreePagerPaneElement >> initializeEventHandlers [
	self
		when: GtPhlowObjectToSelect
			do: [ :anEvent | self onGtPhlowObjectToSelect: anEvent ];
		when: GtPhlowObjectToDeselect
			do: [ :anEvent | self onGtPhlowObjectToDeselect: anEvent ];
		when: GtPhlowObjectToSpawn
			do: [ :anEvent | self onGtPhlowObjectToSpawn: anEvent ].

	keysEventHandler := GtTreePagerPaneKeyEventHandler new paneElement: self.
]

{ #category : #initialization }
GtTreePagerPaneElement >> initializeFollowingsElement [
	followingsElement := GtTreePagerPaneCompressedFollowingsElement new
			margin: (BlInsets left: 5)
]

{ #category : #'api - requests' }
GtTreePagerPaneElement >> maximize [
	maximizerAptitude dispatchEvent: BrWithMaximizerAptitudeMaximizeWish new
]

{ #category : #actions }
GtTreePagerPaneElement >> minimize [
	maximizerAptitude isMaximized
		ifTrue: [ contentElement fireEvent: BrMaximizerHostMinimizeWish new ]
]

{ #category : #accessing }
GtTreePagerPaneElement >> navigationContext [
	<return: #GtTreePagerPaneNavigationContext>
	self contentElementDo: [ :aContentElement |
		^ aContentElement navigationContext ].
	^ nil
]

{ #category : #initialization }
GtTreePagerPaneElement >> newBasicDropdownMenuElement [
	^ GtInspectorRoundButtonStencil new asElement
		exact: GtTreePagerConstants cornerButtonSize;
		icon: self newDropdownDownwardsIcon
]

{ #category : #initialization }
GtTreePagerPaneElement >> newBasicToolbarElement [
	^ BrToolbar new
		aptitude: (BrGlamorousToolbarAptitude new spacing: GtTreePagerConstants toolbarSpacing);
		clipChildren: false;
		constraintsDo: [ :c | 
			c ignoreByLayout.
			c
				margin: (BlInsets right: (GtTreePagerConstants cornerButtonSize x negated // 2) - GtTreePagerConstants toolbarSpacing).
			c ignored horizontal alignRightAt: 1.0.
			c ignored vertical alignCenterAt: 0.0 ]
]

{ #category : #initialization }
GtTreePagerPaneElement >> newDropdownDownwardsIcon [
	^ BrGlamorousVectorIcons downwards asElement margin: (BlInsets top: 2)
]

{ #category : #initialization }
GtTreePagerPaneElement >> newDropdownMaximizeIcon [
	^ BrGlamorousVectorIcons add
]

{ #category : #initialization }
GtTreePagerPaneElement >> newDropdownMenuElement [
	^ (self
		newPaneDropdownMenuButtonWithId: #'tree-pager--dropdown-menu-button'
		menu: [ self newDropdownMenuModel ])
		actionWithModifiers: [ :aButton :aButtonModel :anEvent | self onDropdownWithModifiersCollapseClick: anEvent ];
		actionWithModifiers: [ :aButton :aButtonModel :anEvent | self onDropdownWithModifiersRemoveClick: anEvent ];
		addAptitude: (GtPhlowBrowseDefinitionAptitude new
				definition: [ GtMethodCoderTool
						compiledMethod: GtTreePagerPaneElement >> #newDropdownMenuElement
						selfObjectHolder: (GtPhlowObject forValue: self) ])
]

{ #category : #initialization }
GtTreePagerPaneElement >> newDropdownMenuModel [
	| aLinkModel aMenuItems |
	self hasPaneModel ifFalse: [ ^ nil ].
	aLinkModel := self paneModel previousLink.
	aLinkModel ifNil: [ ^ nil ].

	aMenuItems := BrMenuItems new.
	GtTreePagerPaneNormalDropdownMenuTarget
		actionsForObject: self paneModel
		collect: [ :eachAction | 
			eachAction
				asMenuItem: [ :aMenuItem | 
					aMenuItems addItem: aMenuItem ]
				withHostElement: contentElement ].

	^ aMenuItems
]

{ #category : #initialization }
GtTreePagerPaneElement >> newDropdownRemoveIcon [
	^ BrGlamorousVectorIcons cancel
]

{ #category : #initialization }
GtTreePagerPaneElement >> newMaximizedDropdownMenuElement [
	^ self
		newPaneDropdownMenuButtonWithId: #'tree-pager--maximized-dropdown-menu-button'
		menu: [ self newMaximizedDropdownMenuModel ]
]

{ #category : #initialization }
GtTreePagerPaneElement >> newMaximizedDropdownMenuModel [
	| aLinkModel aMenuItems |
	self hasPaneModel ifFalse: [ ^ nil ].
	aLinkModel := self paneModel previousLink.
	aLinkModel ifNil: [ ^ nil ].

	aMenuItems := BrMenuItems new.
	GtTreePagerPaneMaximizedDropdownMenuTarget
		actionsForObject: self paneModel
		collect: [ :eachAction | 
			eachAction
				asMenuItem: [ :aMenuItem | aMenuItems addItem: aMenuItem ]
				withHostElement: contentElement ].

	^ aMenuItems.
]

{ #category : #initialization }
GtTreePagerPaneElement >> newMaximizedToolbarElement [
	| allElements lt100Elements gt100Elements |
	lt100Elements := OrderedCollection new.
	gt100Elements := OrderedCollection new.
	allElements := GtTreePagerPaneMaximizedTopRightToolbarTarget
			actionsForObject: self paneModel
			collect: [ :eachAction | 
				eachAction
					asTreePagerToolbarElement: [ :anElement | 
						anElement viewModel ifNil: [ anElement viewModel: BrWidgetModel new ].
						eachAction priority > 100
							ifTrue: [ gt100Elements add: anElement ]
							ifFalse: [ lt100Elements add: anElement ].
						anElement ]
					withHostElement: contentElement ].
	^ self newBasicToolbarElement
			id: #'tree-pager--maximized-toolbar';
			addItems: lt100Elements;
			addItem: self newMaximizedDropdownMenuElement;
			addItems: gt100Elements
]

{ #category : #initialization }
GtTreePagerPaneElement >> newPaneDropdownMenuButtonWithId: anId menu: aMenuBlock [
	| aButton aRoundAptitude |
	aButton := self newBasicDropdownMenuElement.
	aRoundAptitude := aButton aptitude.
	^ aButton
		id: anId;
		addAptitude: (BrGlamorousWithExplicitDropdownAptitude new
				handle: [ self newBasicDropdownMenuElement
							aptitudeDo: [ :aHandleAptitude | aHandleAptitude shadowEnabled: false ];
							yourself ]
					menu: aMenuBlock;
				when: BrDropdownIsVisible do: [ aRoundAptitude shadowEnabled: false ];
				when: BrDropdownIsHidden do: [ aRoundAptitude shadowEnabled: true ])
]

{ #category : #'private - event handling' }
GtTreePagerPaneElement >> onBlMouseEnterEvent: aBlMouseEnterEvent [
	"Can be removed"

	
]

{ #category : #'private - event handling' }
GtTreePagerPaneElement >> onBlMouseLeaveEvent: anEvent [
	"Can be removed"

	
]

{ #category : #'private - event management' }
GtTreePagerPaneElement >> onDropdownWithModifiersCollapseClick: anEvent [
	anEvent consumed: true.
	self hasPaneModel ifFalse: [ ^ self ].
	self paneModel depthIndex = 1 ifTrue: [ ^ self ].

	anEvent modifiers isSoftPrimaryModifierOnly ifFalse: [ ^ self ].

	dropdownElement dispatchEvent: BrDropdownHideWish new.
	self paneModel collapseOrSelect
]

{ #category : #'private - event management' }
GtTreePagerPaneElement >> onDropdownWithModifiersMaximizeClick: anEvent [
	anEvent consumed: true.
	self hasPaneModel ifFalse: [ ^ self ].

	anEvent modifiers isSoftShiftPrimaryModifierOnly ifFalse: [ ^ self ].

	dropdownElement dispatchEvent: BrDropdownHideWish new.
	self maximize
]

{ #category : #'private - event management' }
GtTreePagerPaneElement >> onDropdownWithModifiersRemoveClick: anEvent [
	anEvent consumed: true.
	self hasPaneModel ifFalse: [ ^ self ].

	anEvent modifiers isSoftShiftPrimaryModifierOnly ifFalse: [ ^ self ].

	dropdownElement dispatchEvent: BrDropdownHideWish new.
	self paneModel aboutToRemoveFromPreviousPane
]

{ #category : #'private - event handling' }
GtTreePagerPaneElement >> onGtPhlowObjectToDeselect: anEvent [
	self paneModel ifNil: [ ^ self ].
	anEvent consumed: true.
	self paneModel removeLink
]

{ #category : #'private - event handling' }
GtTreePagerPaneElement >> onGtPhlowObjectToSelect: anEvent [
	| aSelectedPane |
	self paneModel ifNil: [ ^ self ].
	anEvent consumed: true.
	aSelectedPane := GtTreePagerPaneModel new
			phlowTool: anEvent tool;
			selectionState: anEvent selectionState.
	self paneModel selectPane: aSelectedPane.

	aSelectedPane isSpawned ifFalse: [ ^ self ].
	BlTaskAction
		enqueueElement: self
		action: [ self
				fireEvent: (GtTreePagerScrollToColumnWish new column: self paneModel depthIndex) ]
]

{ #category : #'private - event handling' }
GtTreePagerPaneElement >> onGtPhlowObjectToSpawn: anEvent [
	| aSpawnedPane |
	self paneModel ifNil: [ ^ self ].
	anEvent consumed: true.
	aSpawnedPane := GtTreePagerPaneModel new
			phlowTool: anEvent tool;
			selectionState: anEvent selectionState;
			expand.
	self paneModel spawnPane: aSpawnedPane.

	BlTaskAction
		enqueueElement: self
		action: [ self
				fireEvent: (GtTreePagerScrollToColumnWish new column: self paneModel depthIndex) ]
]

{ #category : #deprecated }
GtTreePagerPaneElement >> onGtTreePagerLinkModelStateChanged: anAnnouncement [
	anAnnouncement paneModel = self paneModel ifFalse: [ ^ self ].
	
	BlTaskAction enqueueElement: self action: [ self updateToolbarElement ]
]

{ #category : #deprecated }
GtTreePagerPaneElement >> onGtTreePagerPaneModelFollowingPanesChanged: anAnnouncement [
	anAnnouncement paneModel = self paneModel ifFalse: [ ^ self ]
]

{ #category : #'private - event handling' }
GtTreePagerPaneElement >> onGtTreePagerPaneModelMaximizeRequest: anAnnouncement [
	anAnnouncement paneModel = self paneModel ifFalse: [ ^ self ].

	BlTaskAction enqueueElement: self action: [ self maximize ]
]

{ #category : #'api - event managing' }
GtTreePagerPaneElement >> onModifiersEvent: anEvent [
	"I update the dropdown element based on event modifiers.
	NOTE: can be deleted, it was moved to `GtTreePagerPaneKeyEventHandler>>#onModifiersEvent:`"

	anEvent modifiers isSoftPrimaryModifierOnly
		ifTrue: [ ^ self updateDropdownElementToCollapseIcon ].

	anEvent modifiers isSoftShiftPrimaryModifierOnly
		ifTrue: [ ^ self updateDropdownElementToRemoveIcon ].

	self updateDropdownElementToDownwardsIcon
]

{ #category : #'api - pane model' }
GtTreePagerPaneElement >> onPaneModelChanged [
	super onPaneModelChanged.
	contentElement paneModel: self paneModel.
	followingsElement paneModel: self paneModel.
	
	self updateElement.
]

{ #category : #'accessing - ui' }
GtTreePagerPaneElement >> outgoingLinkElements [
	^ followingsElement outgoingLinkElements
]

{ #category : #drawing }
GtTreePagerPaneElement >> paintMeAndChildrenOn: aCompositorPainter offset: anOffset [
	| aClip |
	aClip := self paneTransitionClip
			ifNil: [ ^ super paintMeAndChildrenOn: aCompositorPainter offset: anOffset ].

	self wantsSeparateCompositingLayer
		ifFalse: [ paneTransitionLayer := nil.
			^ self
				paintPaneTransitionOn: aCompositorPainter
				offset: anOffset
				clip: aClip ].

	paneTransitionLayer := BlCompositionLeftoverStateLayer new
			state: (self paneTransitionStateFor: aClip);
			yourself.
	aCompositorPainter
		pushLayer: paneTransitionLayer
		offset: anOffset
		bounds: self invalidationBounds
		compositing: self compositingMode
		thenPaint: [ :aClippedPainter :aClippedOffset | super paintMeAndChildrenOn: aClippedPainter offset: aClippedOffset ]
]

{ #category : #drawing }
GtTreePagerPaneElement >> paintPaneTransitionOn: aCompositorPainter offset: anOffset clip: aClip [
	| aPaintBlock aTransitionOffset |
	aClip hasPositiveExtent ifFalse: [ ^ self ].
	aPaintBlock := [ :aPainter :aPaintOffset | 
		aPainter
			applyClip: aClip
			offset: aPaintOffset
			thenPaint: [ :aClippedPainter :aClippedOffset | super paintMeAndChildrenOn: aClippedPainter offset: aClippedOffset ] ].
	aTransitionOffset := self paneTransitionOffset.
	aTransitionOffset isZero
		ifTrue: [ aPaintBlock value: aCompositorPainter value: anOffset ]
		ifFalse: [ aCompositorPainter
				applyTransform: (BlMatrix2D translation: aTransitionOffset)
				offset: anOffset
				thenPaint: aPaintBlock ]
]

{ #category : #'private - animation' }
GtTreePagerPaneElement >> paneTransitionClip [
	| aBounds |
	expansionBounds ifNil: [ ^ self spawnRevealClip ].
	aBounds := self invalidationBounds.
	^ aBounds left @ aBounds top corner: aBounds right @ expansionBounds height
]

{ #category : #'private - animation' }
GtTreePagerPaneElement >> paneTransitionOffset [
	^ expansionBounds
		ifNil: [ 0 @ 0 ]
		ifNotNil: [ :aRectangle | aRectangle origin ]
]

{ #category : #'private - animation' }
GtTreePagerPaneElement >> paneTransitionStateFor: aClip [
	| aState anOffset |
	aState := BlCompositionPainterState new.
	anOffset := self paneTransitionOffset.
	anOffset isZero
		ifFalse: [ aState pushTransform: (BlMatrix2D translation: anOffset) offset: 0 @ 0 ].
	aClip ifNotNil: [ aState pushClip: aClip offset: 0 @ 0 ].
	^ aState
]

{ #category : #accessing }
GtTreePagerPaneElement >> realToolElementDo: aBlock [
	self contentElementDo: [ :aContentElement | 
		aContentElement realToolElementDo: aBlock ]
]

{ #category : #'api - updating' }
GtTreePagerPaneElement >> showDropdownElement [
	dropdownElement
		ifNotNil: [ :anElement | anElement visibility: BlVisibility visible ]
]

{ #category : #deprecated }
GtTreePagerPaneElement >> showMaximizeButton [
	maximizerAptitude showMaximizeButton
]

{ #category : #'api - updating' }
GtTreePagerPaneElement >> showToolbarElements [
	self showMaximizeButton.
	self showTopRightElement
]

{ #category : #'api - updating' }
GtTreePagerPaneElement >> showTopRightElement [
	topRightToolbar
		ifNotNil: [ :anElement | anElement visibility: BlVisibility visible ]
]

{ #category : #animation }
GtTreePagerPaneElement >> spawnRevealClip [
	| aProgress aWidth aBounds |
	aProgress := self spawnRevealProgress.
	aProgress >= 1 ifTrue: [ ^ nil ].
	aWidth := self width * aProgress.
	aWidth isZero ifTrue: [ ^ 0 @ 0 extent: 0 @ 0 ].

	aBounds := self invalidationBounds.
	^ aBounds left @ aBounds top corner: aWidth @ aBounds bottom
]

{ #category : #animation }
GtTreePagerPaneElement >> spawnRevealProgress [
	^ spawnRevealAnimation
		ifNil: [ 1.0 ]
		ifNotNil: [ :anAnimation | anAnimation computeDelta: anAnimation progress ]
]

{ #category : #animation }
GtTreePagerPaneElement >> stopSpawnReveal [
	| anAnimation |
	anAnimation := spawnRevealAnimation ifNil: [ ^ self ].
	self finishSpawnReveal.
	self dequeueTask: anAnimation.
	anAnimation stopIfRunning
]

{ #category : #'api - pane model' }
GtTreePagerPaneElement >> subscribeToPaneModel [
	super subscribeToPaneModel.

	self paneModel announcer weak
		when: GtTreePagerPaneModelMaximizeRequest
			send: #onGtTreePagerPaneModelMaximizeRequest:
			to: self
]

{ #category : #accessing }
GtTreePagerPaneElement >> toolElement [
	^ contentElement toolElement
]

{ #category : #accessing }
GtTreePagerPaneElement >> toolElementDo: aBlock [
	self toolElement ifNotNil: aBlock
]

{ #category : #'api - pane model' }
GtTreePagerPaneElement >> unsubscribeFromPaneModel [
	super unsubscribeFromPaneModel.

	self paneModel announcer unsubscribe: self
]

{ #category : #'private - updating' }
GtTreePagerPaneElement >> updateDropdownElementToCollapseIcon [
	dropdownElement ifNil: [ ^ self ].

	self paneModel ifNil: [ ^ self ].
	self paneModel depthIndex = 1
		ifTrue: [ ^ self updateDropdownElementToDownwardsIcon ].

	dropdownElement userData
		at: #gtTreePagerDropdownElementState
		ifPresent: [ :aSymbol | aSymbol = #collapse ifTrue: [ ^ self ] ]
		ifAbsent: [  ].

	dropdownElement userData at: #gtTreePagerDropdownElementState put: #collapse.

	^ dropdownElement
		icon: BrGlamorousVectorIcons collapsebar;
		label: 'Collapse pane'
]

{ #category : #'private - updating' }
GtTreePagerPaneElement >> updateDropdownElementToDownwardsIcon [
	dropdownElement ifNil: [ ^ self ].

	dropdownElement userData
		at: #gtTreePagerDropdownElementState
		ifPresent: [ :aSymbol | aSymbol = #downwards ifTrue: [ ^ self ] ]
		ifAbsent: [  ].

	dropdownElement userData at: #gtTreePagerDropdownElementState put: #downwards.

	^ dropdownElement
		icon: self newDropdownDownwardsIcon;
		label: 'Display menu'
]

{ #category : #'private - updating' }
GtTreePagerPaneElement >> updateDropdownElementToMaximizeIcon [
	dropdownElement ifNil: [ ^ self ].

	dropdownElement userData
		at: #gtTreePagerDropdownElementState
		ifPresent: [ :aSymbol | aSymbol = #maximize ifTrue: [ ^ self ] ]
		ifAbsent: [  ].

	dropdownElement userData at: #gtTreePagerDropdownElementState put: #maximize.

	^ dropdownElement
		icon: self newDropdownMaximizeIcon;
		label: 'Maximize pane'
]

{ #category : #'private - updating' }
GtTreePagerPaneElement >> updateDropdownElementToRemoveIcon [
	dropdownElement ifNil: [ ^ self ].

	self paneModel ifNil: [ ^ self ].
	self paneModel depthIndex = 1
		ifTrue: [ ^ self updateDropdownElementToDownwardsIcon ].
	
	dropdownElement userData
		at: #gtTreePagerDropdownElementState
		ifPresent: [ :aSymbol | aSymbol = #remove ifTrue: [ ^ self ] ]
		ifAbsent: [  ].

	dropdownElement userData at: #gtTreePagerDropdownElementState put: #remove.

	^ dropdownElement
		icon: self newDropdownRemoveIcon;
		label: 'Remove pane'
]

{ #category : #'private - updating' }
GtTreePagerPaneElement >> updateElement [
	self updateToolbarElement
]

{ #category : #'private - animation' }
GtTreePagerPaneElement >> updatePaneTransitionClip: aClip [
	(paneTransitionLayer notNil
		and: [ paneTransitionLayer hasParent and: [ self wantsSeparateCompositingLayer ] ])
		ifFalse: [ ^ self invalidate ].

	paneTransitionLayer state: (self paneTransitionStateFor: aClip).
	self isAttachedToSceneGraph
		ifTrue: [ self space markNeedsCompositionPaint: self from: self.
			self onRepaintRequested ]
]

{ #category : #'private - updating' }
GtTreePagerPaneElement >> updateToolbarElement [
	| allElements oldElements lt100Elements gt100Elements |
	self hasPaneModel ifFalse: [ ^ self ].
	lt100Elements := OrderedCollection new.
	gt100Elements := OrderedCollection new.
	allElements := GtTreePagerPaneNormalTopRightToolbarTarget
			actionsForObject: self paneModel
			collect: [ :eachAction | 
				eachAction
					asTreePagerToolbarElement: [ :anElement | 
						anElement viewModel ifNil: [ anElement viewModel: BrWidgetModel new ].
						eachAction priority > 100
							ifTrue: [ gt100Elements add: anElement ]
							ifFalse: [ lt100Elements add: anElement ].
						anElement ]
					withHostElement: contentElement ].

	oldElements := topRightToolbar removeAllItems.
	topRightToolbar addItems: lt100Elements.
	topRightToolbar addItem: dropdownElement.
	topRightToolbar addItems: gt100Elements
]
