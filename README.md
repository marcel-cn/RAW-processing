# RAW-processing
Raw Workflow processing and automation

Script created for use in MS Windows 11 with Powershell.
## Desqueeze Anamorphic RAW-files for use in Lightroom Clasic
As for now, Adobe LrC doesn't have any workflow to process Anamorph RAW-files directly.
Yes, you could open them with Adobe Bridge and process it directly in Adobe CameraRAW. There is an anamorph correction availble. But the results are not written to your LrC Catalog.

But there is a simple process that can be used.
Adobe LrC reads Metadata of RAW files and applies some general settings to the RAW in LrC Catalog.
The DNG standard has something in its Metadata, that sets the "DefaultScale" pixel ratio (Default=1:1).
The Metadata can easily be modified by EXIFTOOL, and needs to be changed to the anamorph squeeze factor by the lense used. For this is "1.33 1.0" for my 1.33x Lenses.
All we need to do, is converting the cameras RAW file to DNG and apply the new DefaultScale.

The convert-Anamorph.ps1 checks if Adobe DNG Converter is installed, downloads and istalls it, as well as EXIFTOOL.
The script scanns all files except the exclusions ($excludeExtensions) in the directory for Metadata that matches your Lenses ($AnamorphLenses).
These files will be converted to DNG.
After the conversion, all DNG that still matching your LensID's, are set by EXIFTOOL with the new DefaultScale.

When you open them in Windows Photos Viewer, these files will only show the jpeg preview, which is still in its original 4:3 (or what your camers uses).
As soon you import them in Adobe LrC Catalog, the jepeg preview will be replaced by LrC's own preview data from your Catalog. This may take some seconds on first load or when changeing to RAW Development.
Now your pictures shot with anamorph lenses (1.33x) are shown desqueezed with 6895x3888 pixel (16:9) instead of 5184x3888 (4:3).
Aspect ratio and pixel depend on your camera. Data above is for MFT from my OM System OM-1 and SIRUI 20mm/F1.8 AF Lens.
