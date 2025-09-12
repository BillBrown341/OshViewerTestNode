# OpenSensorHub Build and Deployment

---

## Repositories

https://github.com/Botts-Innovative-Research/osh-node

### Synopsis

The repository contains the source necessary to build a new OSH node with all available submodules by default. These
open source technologies ```osh-core``` and ```osh addons``` are referred to by the respective repositories and they are
employed as “submodules”.

This project supports an OSGi and non-OSGi build. The OSGi build allows for module ```bundles``` to be downloaded and
installed dynamically. This functionality provides extending the supported capabilities of a node without having to
shutdown and restart the node in order to register the new modules for use. The OSGi build requires building a
deployable core Zip Archive and a seperate OSGi bundles Zip archive to be hosted separately though referenceable by one
or more OpenSensorHub node instances.

The non-OSGi build (referred to herein as ```classic```) is a self contained distribution containing all the modules to
be deployed in a single Zip archive. This distribution supports updating but requires the administrator user to shutdown
the node, manually copy new modules into the target libraries directory, and restart.

In either distribution model, any newly added modules must be configured within the OpenSensorHub administration panel.

## Git Checkout

To check out the source code it is important to remember that ```osh-core``` and ```osh-addons``` are submodules to the
project as well as possibly other customer or project specific code bases, Therefore a recursive checkout is necessary.
The following command will allow you to check out the complete source code including submodules.

```git clone -–recursive https://github.com/Botts-Innovative-Research/osh-node```

---

## Building the Project

Each OpenSensorHub Node is a Jetty web server, whether ```OSGi``` based or ```classic```. The project makes use of
```Gradle``` and contains the ```Gradle wrapper``` necessary to execute the build and if desired unit tests.

#### Switches

- **```-x test```:** Add this switch to exclude running tests during build process
- **```-x osgi```:** Add this switch to exclude running OSGi build process

Switches are not mutually exclusive and can be chained in a build command. Examples:

- **``` ./gradlew build -x test```**
- **``` ./gradlew build -x test -x osgi```**

### Building the ```Classic``` Deployment Package

- **``` ./gradlew build```**

The resulting build will be contained in ```./build/distributions/osh-node-*.*.*.zip``` where ```*.*.*``` represents the
version number as given in the project's ```build.gradle```

### Building the ```OSGi``` Deployment Packages

This build is a little more complex but not difficult. Simply, it requires executing two builds: a build of core, and a
build of the OSGi modules. Of course if there is no need to update the core at a specific deployment instance then
building the ```OSGi``` modules is all that is required. Once built, the ```OSGi``` can be hosted at the URL for
download on the target node via that nodes administration panel.

#### Build ```core``` Package

- **``` ./gradlew :osh-core:build```**

The resulting build will be contained in ```./include/osh-core/build/distributions/osh-core-*.*.*.zip``` where
```*.*.*``` represents the version number as given by ```build.gradle``` of ```osh-core``` project.

#### Build ```OSGi``` Bundles Package

- **``` ./gradlew bundlesDistZip```**

The resulting build will be contained in ```/build/distributions/osgi-bundles-*.*.*.zip``` where ```*.*.*``` represents
the version number as given in the project's ```build.gradle```

---

## Node Deployment

Deploying is as simple as copying the Zip archive of the ```classic``` build or the osh-core Zip archive of the
```OSGi``` build to the target destination and extracting the contents. You can then run ```./launch.sh``` in Linux or
```.\launch.bat``` in Windows environment to startup OpenSensorHub.

### Bundles Deployment

OSGi bundle modules require a Web Server such as Apache2, where the bundles can be served.  
A simple example to follow for setting up a web server is
available [here](https://ubuntu.com/tutorials/install-and-configure-apache#1-overview).

To deploy the bundles, copy over the ```osgi-bundles-*.*.*.zip``` and extract into target directory.
Edit the OpenSensorHub node's config.json to point to the webserver's ```bundle index.xml```

```
"bundleRepoUrls": [
    "https://URL/PATH/index.xml"
]
```

---

## Adding Other Repositories as Submodules

### Steps to Add a Submodule

When adding submodules make sure to update the project [build.gradle](./build.gradle) as well as the [settings.gradle](./settings.gradle) as needed. 

___From the web and for reference___

Add the Submodule: Use the git submodule add command followed by the URL of the remote repository you want to include as a submodule. Optionally, specify the target directory where the submodule should be placed. If no directory is specified, it will be named after the remote repository.

git submodule add <remote_url> <destination_folder>

Commit the Submodule: After adding the submodule, you need to commit the changes to your main repository. This includes the .gitmodules file and the submodule directory.

git commit -m "Added the submodule to the project."
git push
Initialize and Update Submodules: When another developer clones your repository, they need to initialize and update the submodules to fetch their content. This can be done using the following commands:

git submodule update --init --recursive
Important Considerations
Submodule Configuration: The .gitmodules file is version-controlled and contains the mapping between the project's URL and the local subdirectory. Ensure that the URL is accessible to other collaborators .
Updating Submodules: To update an existing submodule to the latest commit, use the git submodule update --remote --merge command. This will fetch and merge the latest changes from the submodule repository.
Removing Submodules: To remove a submodule, use the git submodule deinit command followed by git rm. This will delete the local submodule configuration and remove the submodule files from the working directory.
By following these steps, you can effectively manage submodules in your Git repository, ensuring that external dependencies are properly included and maintained.