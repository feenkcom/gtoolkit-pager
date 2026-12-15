"
I exercise the pager integration of {{gtClass:GtInspector}}, which lives in {{gtPackage:GToolkit-Pager-Integration}} so that {{gtPackage:GToolkit-Inspector}} does not depend on {{gtPackage:GToolkit-Pager}}.
"
Class {
	#name : #GtPagerIntegrationInspectorExamples,
	#superclass : #Object,
	#category : #'GToolkit-Pager-Integration-Examples'
}

{ #category : #examples }
GtPagerIntegrationInspectorExamples >> createInPagerOnNumber [
	<gtExample>
	<return: #GtPager>
	| aPager |
	aPager := GtInspector createOn: 42.
	self assert: (aPager isKindOf: GtPagerSettings usedPager).
	^ aPager
]

{ #category : #examples }
GtPagerIntegrationInspectorExamples >> inspectorDoesNotUseTraitOfPager [
	<gtExample>
	<return: #GtInspector>
	self assert: GtInspector traitComposition isEmpty.
	self assert: GtInspector class traitComposition isEmpty.
	self
		assert: (GtInspector >> #createInPager) package name
		equals: #'GToolkit-Pager-Integration'.
	self
		assert: (GtInspector class >> #createOn:) package name
		equals: #'GToolkit-Pager-Integration'.
	^ GtInspector
]

{ #category : #examples }
GtPagerIntegrationInspectorExamples >> inspectorInPagerShowsInspectedObject [
	<gtExample>
	<return: #BlScripter>
	| aScripter |
	aScripter := BlScripter new.
	aScripter element: self createInPagerOnNumber.
	aScripter inspectorStep
		label: 'Assert object type';
		assertInspectedObjectOfType: SmallInteger;
		play.
	^ aScripter
]
