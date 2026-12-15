Class {
	#name : #ManifestGToolkitPager,
	#superclass : #PackageManifest,
	#category : #'GToolkit-Pager-Manifest'
}

{ #category : #accessing }
ManifestGToolkitPager class >> mustNotDependOn [
	^ {'GToolkit-TreePager'.
		'GToolkit-Inspector'}
]

{ #category : #dependencies }
ManifestGToolkitPager class >> mustOnlyDependOn [
	^ {
		'Bloc'.
		'Bloc-Layout'.
		'Bloc-Scripter'.
		'BlocPac-Overlay'.
		'BlocPac-Resizable'.
		'Brick'.
		'Collections-Sequenceable'.
		'Colors'.
		'GToolkit-CommonPager'.
		'GToolkit-Phlow'.
		'GToolkit-Utility-Basic'.
		'Kernel'.
	}
]

{ #category : #testing }
ManifestGToolkitPager class >> shouldValidateBaseline [
	^ true
]
