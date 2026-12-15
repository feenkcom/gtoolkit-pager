Class {
	#name : #GtPagerStep,
	#superclass : #BlDevScripterToolActionStep,
	#category : #'GToolkit-Pager-Scripter'
}

{ #category : #'steps - checks' }
GtPagerStep >> assertPageCountIs: aNumber [
	^ self assert
		label: ('Assert pager page count is {1}' format: {aNumber});
		value: [ :aPager | aPager pages size ] equals: aNumber;
		onParentStepTarget: self;
		onThisOrBreadthFirstChildOfKind: GtPager
]

{ #category : #'steps - interactions' }
GtPagerStep >> clickOnInspectorInspectButtonAtPage: anIndex [
	^ self inspectorStep
		label: ('Inspector at page no. {1}' format: { anIndex });
		referenceSender;
		clickOnInspectButton;
		onThisOrBreadthFirstChildOfKind: GtPager;
		// (GtPagerPageElementId indexed: anIndex)
]

{ #category : #'steps - interactions' }
GtPagerStep >> dragInspectorPlaygroundAtPage: anIndex verticallyBy: aNumber [
	^ self inspectorStep
		label: ('Inspector at page no. {1}' format: { anIndex });
		referenceSender;
		dragPlaygroundVerticallyBy: aNumber;
		onThisOrBreadthFirstChildOfKind: GtPager;
		// (GtPagerPageElementId indexed: anIndex)
]

{ #category : #'steps - interactions' }
GtPagerStep >> setPageAt: aPageIndex widthInSpaceRatio: aRatioNumber [
	"Set pager page width to `aSpace width * aRatioNumber`.
	aRatioNumber is a number between 0.0 and 1.0"

	^ self do
		referenceSender;
		label: ('Set aspect ratio of page number {1} to {2}' 
			format: { aPageIndex. aRatioNumber });
		block: [ :aPage :aUserData :aScripter | 
			aPage width: (aScripter space width * aRatioNumber) asFloat ];
		// (GtPagerPageElementId indexed: aPageIndex)
]
