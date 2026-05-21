#To run the code, 

1- clone this repo

2- GO TO OSF AND DOWNLOAD THE expfiles folder into the main directory of the repo. THESE ARE REQUIRED image/aperture files: bars_nyu.mat, wedgering_nyu.mat, and HCP_content.mat.
https://osf.io/37et2/files/osfstorage


3- Optionally, input your setup info in screensetup.m by adding a case (for accurate deg2pix conversion). If not, will default to PTB outputs.

4- cd into the repo (runme_MT_retinotopy.m) should be in current directory

5- run the script (optionally with debug mode- see comments in script for more details)

6- data will be saved in a subfolder in the same directory, including params of run, screen, stimulus.


# Retinotopic mapping protocol for the following runs:
-bar apertures and moving images
-bar apertures and static images
-wedgering apertures and moving images
-wedgering apertures and static images

Moving images: expand or contract behind the aperture. Image content changes at 2hz.
Static images: stationary. Image context changes at 3hz.


#Images are from the HPC project:
Benson, N. C., Jamison, K. W., Arcaro, M. J., Vu, A. T., Glasser, M. F., Coalson, T. S., ... & Kay, K. (2018). The Human Connectome Project 7 Tesla retinotopy dataset: Description and population receptive field analysis. Journal of vision.

#Contact: 
ezzo.rania@gmail.com
