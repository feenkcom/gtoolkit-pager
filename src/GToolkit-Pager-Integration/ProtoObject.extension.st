Extension { #name : #ProtoObject }

{ #category : #'*GToolkit-Pager-Integration' }
ProtoObject >> gtInspect [
	" (GtInspector forObject: self) openInPager maximized"

	^ BlSpace showTool: [ GtInspectorTool forObject: self ] from: nil
]
