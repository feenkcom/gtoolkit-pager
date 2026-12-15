"
Please describe the package using the class comment of the included manifest class. The manifest class also includes other additional metadata for the package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser
"
Class {
	#name : #ManifestGToolkitPagerIntegrationExamples,
	#superclass : #PackageManifest,
	#category : #'GToolkit-Pager-Integration-Examples-Manifest'
}

{ #category : #dependencies }
ManifestGToolkitPagerIntegrationExamples class >> mustOnlyDependOn [
	^ {
		'Bloc'.
		'Bloc-Scripter'.
		'Colors'.
		'GToolkit-CommonPager'.
		'GToolkit-Inspector'.
		'GToolkit-Inspector-Examples'.
		'GToolkit-Inspector-ViewsAndActions'.
		'GToolkit-Phlow'.
		'Kernel'.
	}
]

{ #category : #testing }
ManifestGToolkitPagerIntegrationExamples class >> shouldValidateBaseline [
	^ true
]
