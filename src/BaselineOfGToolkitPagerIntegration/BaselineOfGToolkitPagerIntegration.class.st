Class {
	#name : #BaselineOfGToolkitPagerIntegration,
	#superclass : #BaselineOf,
	#category : #BaselineOfGToolkitPagerIntegration
}

{ #category : #baseline }
BaselineOfGToolkitPagerIntegration >> baseline: spec [
	<baseline>
	spec for: #'common' do: [
		spec
			baseline: 'GToolkitPager' with: [
				spec repository: 'github://feenkcom/gtoolkit-pager:v0.9.282/src' ].
		spec
			baseline: 'GToolkitInspectorCore' with: [
				spec repository: 'github://feenkcom/gtoolkit-inspector:v0.9.428/src' ].
		spec
			baseline: 'GToolkitInspector' with: [
				spec repository: 'github://feenkcom/gtoolkit-inspector:v0.9.428/src' ].

		spec package: 'GToolkit-Pager-Integration' with: [
			spec requires: #(#GToolkitPager #GToolkitInspectorCore) ].
		spec package: 'GToolkit-Pager-Integration-Examples' with: [
			spec requires: #(#'GToolkit-Pager-Integration' #GToolkitInspector) ].
	]
]
