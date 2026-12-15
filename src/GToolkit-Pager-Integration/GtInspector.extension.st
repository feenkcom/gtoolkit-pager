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
	^ BlSpace openTool: [ GtInspectorTool forObject: anObject ] from: nil
]

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector class >> openOn: anObject from: aSourceElement [
	^ BlSpace
		openTool: [ GtInspectorTool forObject: anObject ]
		from: aSourceElement
]

{ #category : #'*GToolkit-Pager-Integration' }
GtInspector class >> openOn: anObject title: aTitle [
	^ BlSpace new
		openTool: [ GtInspectorTool forObject: anObject ] from: nil;
		title: aTitle
]
