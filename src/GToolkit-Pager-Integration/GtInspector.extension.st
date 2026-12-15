Extension { #name : #GtInspector }

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector >> createInPager [
	<return: #GtPager>
	^ GtPagerSettings usedPager createOn: self
]

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector class >> createOn: anObject [
	| aTool |
	aTool := self newOn: anObject.
	^ aTool createInPager
]

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector class >> openOn: anObject [
	^ BlSpace new
		inPager: [ GtInspectorTool forObject: self new ];
		show
]

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector class >> openOn: anObject from: aSourceElement [
	^ BlSpace new
		inPager: [ GtInspectorTool forObject: self new ];
		showFrom: aSourceElement
]

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector class >> openOn: anObject title: aTitle [
	^ BlSpace new
		inPager: [ GtInspectorTool forObject: self new ];
		title: aTitle;
		show
]
