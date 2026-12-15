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
GtPagerIntegrationInspectorExamples >> inspectorInPagerClickInspectSpawnsPane [
	"Demonstrates clicking the inspect button in an inspector within a pager.
	Verifies that a second pane is spawned with the same inspected object."

	<gtExample>
	| aScripter |
	aScripter := GtScripterInspectorStepUsageExamples new scripter.
	aScripter
		element: (GtPagerSettings usedPager createWrappedOn: (GtInspectorTool forObject: 42)).

	aScripter inspectorStep
		label: 'Click on the inspect button';
		clickOnInspectButton;
		play.

	aScripter inspectorStep
		label: 'Check the object in the second pane';
		onPagerPaneWithIndex: 2;
		assertInspectedObjectOfType: SmallInteger;
		play.

	^ aScripter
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
