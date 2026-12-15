Extension { #name : #BlSpace }

{ #category : #'*GToolkit-Pager' }
BlSpace >> inPager: anElementStencilOrPhlowTool [
	"Add a pager with a given element.
	We should prefer to pass GtPhlowTool objects as the first argument."

	self inPager: anElementStencilOrPhlowTool configured: nil
]

{ #category : #'*GToolkit-Pager' }
BlSpace >> inPager: anElementStencilOrPhlowTool configured: aPagerConfiguration [
	"Add a pager with a given element.
	We should prefer to pass GtPhlowTool objects as the first argument."

	| aPager |
	aPager := GtPagerSettings usedPager createWrappedOn: anElementStencilOrPhlowTool.
	aPager maximized.
	aPagerConfiguration ifNotNil: [ aPagerConfiguration applyOn: aPager ].
	self addChild: aPager
]

{ #category : #'*GToolkit-Pager' }
BlSpace >> objectInPager: anObject [
	"Add a pager element with a default object tool."

	| aTool |

	aTool := anObject gtDefaultInspectorTool.
	self withTitleAndIconOfTool: aTool.

	self inPager: [ aTool asElementDo: [ :e | e ] ] asStencil
]

{ #category : #'*GToolkit-Pager' }
BlSpace class >> openTool: aPhlowToolBlock from: anElement [
	"A Phlow tool is either:
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	^ self new openTool: aPhlowToolBlock from: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace >> openTool: aPhlowToolBlock from: anElement [
	"A Phlow tool is either:
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	| aPhlowTool |
	self
		assert: [ aPhlowToolBlock isNotNil ]
		description: [ 'Phlow tool block must be non-nil' ].
	aPhlowTool := aPhlowToolBlock value.
	self
		assert: [ aPhlowTool isNotNil ]
		description: [ 'Phlow tool must be non-nil: {1}' format: {aPhlowToolBlock} ].

	anElement
		ifNil: [ ^ self
				inPager: aPhlowTool;
				withTitleAndIconOfTool: aPhlowTool;
				withCommonSettings;
				show ].

	^ self
		inPager: aPhlowTool;
		withCommonSettings;
		withTitleAndIconOfTool: aPhlowTool;
		showFrom: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace class >> showTool: aPhlowToolBlock from: anElement [
	"A Phlow tool is either:
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	| aPhlowTool aSpace |

	self
		assert: [ aPhlowToolBlock isNotNil ]
		description: [ 'Phlow tool block must be non-nil' ].
	aPhlowTool := aPhlowToolBlock value.
	self
		assert: [ aPhlowTool isNotNil ]
		description: [ 'Phlow tool must be non-nil: { 1 }' format: { aPhlowToolBlock } ].

	aSpace := self new
		inPager: aPhlowTool;
		withTitleAndIconOfTool: aPhlowTool;
		withCommonSettings;
		yourself.

	anElement ifNil: [ ^ aSpace show ].

	^ aSpace showFrom: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace class >> spawnObject: anObject from: anElement [
	"An object is either:
	- spawned to the next pager pane, or
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	^ self new spawnObject: anObject from: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace >> spawnObject: anObject from: anElement [
	"An object is either:
	- spawned to the next pager pane, or
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	^ self spawnTool: [ anObject gtDefaultInspectorTool ] from: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace class >> spawnTool: aPhlowToolBlock from: anElement [
	"A Phlow tool is either:
	- spawned to the next GtPager pane, or
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	^ self new spawnTool: aPhlowToolBlock from: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace >> spawnTool: aPhlowToolBlock from: anElement [
	"A Phlow tool is either:
	- spawned to the next GtPager pane, or
	- displayed as a new GtWorld tab, or
	- opened in a new window."

	<return: #BlSpace or: nil>
	| aPhlowTool anEvent |
	self
		assert: [ aPhlowToolBlock isNotNil ]
		description: [ 'Phlow tool block must be non-nil' ].
	aPhlowTool := aPhlowToolBlock value.
	self
		assert: [ aPhlowTool isNotNil ]
		description: [ 'Phlow tool must be non-nil: {1}' format: { aPhlowToolBlock } ].
	
	anElement ifNil: [ 
		^ self
			inPager: aPhlowTool;
			withCommonSettings;
			show ].

	anEvent := anElement phlow spawnTool: aPhlowTool.
	anEvent isConsumed ifTrue: [ ^ nil ].
	
	^ self inPager: aPhlowTool;
		withCommonSettings;
		showFrom: anElement
]

{ #category : #'*GToolkit-Pager' }
BlSpace >> withTitleAndIconOfTool: aPhlowTool [
	self title: (GtPhlowTitleLabelBuilder longLabel: [ aPhlowTool title ]) build.
	self icon: aPhlowTool icon
]
