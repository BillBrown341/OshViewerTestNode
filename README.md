# OpenSensorHub Build and Deployment


## Repositories

https://github.com/Botts-Innovative-Research/socom


### Synopsis
The current “node” source code of OpenSensorHub is located at GitLab.  The repositories contain the source necessary to build a new OSH node, driver, processes, libraries, but also make use of OpenSensorHub open source ```core``` and ```addons```.  These open source technologies are referred to by the respective repositories they are employed as “submodules”. This project supports an OSGi and non-OSGi build.

The OSGi build allows for module ```bundles``` to be downloaded and installed dynamically.  This functionality provides extending the supported capabilities of a node without having to shutdown and restart the node in order to register the new modules for use.  The OSGi build requires building a deployable core Zip Archive and a seperate OSGi bundles Zip archive to be hosted separately though referenceable by one or more OpenSensorHub node instances.

The non-OSGi build (referred to herein as ```classic```) is a self contained distribution containing all the modules to be deployed in a single Zip archive.  This distribution supports updating but requires the administrator user to shutdown the node, manually copy new modules into the target libraries directory, and restart.

In either distribution model, any newly added modules must be configured within the OpenSensorHub administration panel.


## Git Checkout
To check out the source code it is important to remember that ```core``` and ```addons``` are submodules to the project so a recursive checkout is necessary.  The following command will allow you to check out the complete source code including submodules.

```git clone -–recursive https://github.com/Botts-Innovative-Research/socom```


## Building the Project

Each OpenSensorHub Node is a Jetty web server, whether ```OSGi``` based or ```classic```.  The project makes use of ```Gradle``` and contains the ```Gradle wrapper``` necessary to execute the build and if desired unit tests.

#### Switches


- **```-x test```:** Add this switch to exclude running tests during build process
- **```-x osgi```:** Add this switch to exclude running OSGi build process

Switches are not mutually exclusive and can be chained in a build command. Examples:
- **``` ./gradlew build -x test```**
- **``` ./gradlew build -x test -x osgi```**


### Building the ```Classic``` Deployment Package

- **``` ./gradlew build```**

The resulting build will be contained in ```./build/distributions/osh-node-*.*.*.zip``` where ```*.*.*``` represents the version number as given in the project's ```build.gradle```

### Building the ```OSGi``` Deployment Packages

This build is a little more complex but not difficult.  Simply, it requires executing two builds: a build of core, and a build of the OSGi modules.  Of course if there is no need to update the core at a specific deployment instance then building the ```OSGi``` modules is all that is required.  Once built, the ```OSGi``` can be hosted at the URL for download on the target node via that nodes administration panel.

#### Build ```core``` Package

- **``` ./gradlew :osh-core:build```**

The resulting build will be contained in ```./include/osh-core/build/distributions/osh-core-*.*.*.zip``` where ```*.*.*``` represents the version number as given by ```build.gradle``` of ```osh-core``` project.

#### Build ```OSGi``` Bundles Package

- **``` ./gradlew bundlesDistZip```**

The resulting build will be contained in ```/build/distributions/osgi-bundles-*.*.*.zip``` where ```*.*.*``` represents the version number as given in the project's ```build.gradle```

## Node Deployment

Deploying is as simple as copying the Zip archive of the ```classic``` build or the osh-core Zip archive of the ```OSGi``` build to the target destination and extracting the contents.  You can then run ```./launch.sh``` in Linux or ```.\launch.bat``` in Windows environment to startup OpenSensorHub.

### Bundles Deployment

OSGi bundle modules require a Web Server such as Apache2, where the bundles can be served.  
A simple example to follow for setting up a web server is available [here](https://ubuntu.com/tutorials/install-and-configure-apache#1-overview).

To deploy the bundles, copy over the ```osgi-bundles-*.*.*.zip``` and extract into target directory.
Edit the OpenSensorHub node's config.json to point to the webserver's ```bundle index.xml```

```
"bundleRepoUrls": [
    "https://URL/PATH/index.xml"
]
```

