Enterprise360 – Gradle Command Cheat Sheet
A practical reference guide for building, running, testing, and managing Gradle projects in Enterprise360.

Environment
The following examples assume this environment:


Configuration	Value
Root directory	A:\Enterprise360
Gateway module	backend/services/gateway
Gradle Wrapper	gradlew.bat
Shell	Windows PowerShell
Gradle project path	:backend:services:gateway
Note: The Gradle project path assumes nested project inclusion is configured in the root settings.gradle.kts.

1. Project Information

Command	Description
.\gradlew.bat projects	List all projects and subprojects
.\gradlew.bat tasks	List available root tasks
.\gradlew.bat tasks --all	List all available tasks
.\gradlew.bat properties	Display root project properties
.\gradlew.bat :backend:services:gateway:properties	Display gateway properties
.\gradlew.bat help	Display Gradle help
.\gradlew.bat --version	Display Gradle and JVM versions
2. Build Commands

Command	Description
.\gradlew.bat build	Build all projects
.\gradlew.bat clean	Clean all projects
.\gradlew.bat clean build	Clean and build everything
.\gradlew.bat assemble	Assemble outputs without running tests
.\gradlew.bat check	Run verification tasks
.\gradlew.bat build --continue	Continue building other projects after failures
.\gradlew.bat build --refresh-dependencies	Refresh dependency resolution
3. Gateway-Specific Commands
These commands operate specifically on the gateway module.


Command	Description
.\gradlew.bat :backend:services:gateway:compileJava	Compile Java source files
.\gradlew.bat :backend:services:gateway:compileTestJava	Compile test source files
.\gradlew.bat :backend:services:gateway:test	Run gateway tests
.\gradlew.bat :backend:services:gateway:build	Build gateway
.\gradlew.bat :backend:services:gateway:clean	Clean gateway
.\gradlew.bat :backend:services:gateway:assemble	Assemble gateway artifacts
.\gradlew.bat :backend:services:gateway:bootRun	Run gateway application
.\gradlew.bat :backend:services:gateway:bootJar	Build executable Spring Boot JAR
.\gradlew.bat :backend:services:gateway:tasks --all	List gateway tasks
4. Application Execution
Run normally

powershell
.\gradlew.bat :backend:services:gateway:bootRun
Run with debug logging

powershell
.\gradlew.bat :backend:services:gateway:bootRun --args='--debug'
Run on another port

powershell
.\gradlew.bat :backend:services:gateway:bootRun --args='--server.port=9090'
Run with a specific Spring profile

powershell
.\gradlew.bat :backend:services:gateway:bootRun --args='--spring.profiles.active=dev'
Run with multiple arguments

powershell
.\gradlew.bat :backend:services:gateway:bootRun --args='--server.port=9090 --spring.profiles.active=dev'
5. Testing Commands
Run all project tests

powershell
.\gradlew.bat test
Run gateway tests

powershell
.\gradlew.bat :backend:services:gateway:test
Run a specific test class

powershell
.\gradlew.bat :backend:services:gateway:test --tests "*GatewayApplicationTests"
Run tests matching a pattern

powershell
.\gradlew.bat :backend:services:gateway:test --tests "*Gateway*"
Show detailed test output

powershell
.\gradlew.bat :backend:services:gateway:test --info
Rerun tests without using cached results

powershell
.\gradlew.bat :backend:services:gateway:test --rerun-tasks
6. Dependency Management
Display all dependencies

powershell
.\gradlew.bat :backend:services:gateway:dependencies
Display compile dependencies

powershell
.\gradlew.bat :backend:services:gateway:dependencies --configuration compileClasspath
Display runtime dependencies

powershell
.\gradlew.bat :backend:services:gateway:dependencies --configuration runtimeClasspath
Find why a dependency is included

powershell
.\gradlew.bat :backend:services:gateway:dependencyInsight --dependency spring-boot-starter-web --configuration runtimeClasspath
7. Troubleshooting and Debugging

Option	Purpose
--info	Display more detailed logs
--debug	Display detailed debugging logs
--stacktrace	Display exception stack traces
--scan	Generate a Gradle build scan
--warning-mode all	Display all Gradle warnings
--no-build-cache	Disable build cache
--rerun-tasks	Force task execution
--offline	Build without network access
--stop	Stop Gradle daemons
--status	Display Gradle daemon status
--no-daemon	Run without a persistent daemon
Example: Run with detailed diagnostics

powershell
.\gradlew.bat :backend:services:gateway:bootRun --stacktrace --info
8. Spring Boot JAR Execution
Step 1: Build executable JAR

powershell
.\gradlew.bat :backend:services:gateway:bootJar
Step 2: Locate generated JAR

text
backend/services/gateway/build/libs/
Step 3: Run the JAR

powershell
java -jar backend/services/gateway/build/libs/gateway-0.0.1-SNAPSHOT.jar
Note: The exact JAR filename depends on your Gradle project configuration.

9. Environment Variables
Set environment variable

powershell
$env:CORE_PLATFORM_DB_PASSWORD = "your-password"
Run application

powershell
.\gradlew.bat :backend:services:gateway:bootRun
Check environment variable

powershell
echo $env:CORE_PLATFORM_DB_PASSWORD
Remove environment variable

powershell
Remove-Item Env:CORE_PLATFORM_DB_PASSWORD
Security note: Never commit actual passwords, API keys, or other secrets to source control.

10. Recommended Daily Development Workflow
These are the commands most frequently needed during development.

1. Compile

powershell
.\gradlew.bat :backend:services:gateway:compileJava
2. Run tests

powershell
.\gradlew.bat :backend:services:gateway:test
3. Start application

powershell
.\gradlew.bat :backend:services:gateway:bootRun
4. Build production JAR

powershell
.\gradlew.bat :backend:services:gateway:bootJar
5. Build everything

powershell
.\gradlew.bat clean build
11. PowerShell Shortcuts
For frequently used microservices, create reusable PowerShell functions.

Step 1: Open PowerShell profile

powershell
notepad $PROFILE
Step 2: Add the following functions

powershell
function gw {
    .\gradlew.bat @args
}

function gateway {
    .\gradlew.bat :backend:services:gateway:bootRun
}

function gateway-test {
    .\gradlew.bat :backend:services:gateway:test
}

function gateway-build {
    .\gradlew.bat :backend:services:gateway:build
}
Step 3: Reload PowerShell profile

powershell
. $PROFILE
Step 4: Use shortcuts

powershell
gw projects
gateway
gateway-test
gateway-build
12. Best Practices for Enterprise360
Use Gradle Wrapper: Always use gradlew.bat instead of relying on a globally installed Gradle version.
Use fully qualified project paths: Standardize on paths such as :backend:services:gateway and :backend:services:identity.
Centralize dependency versions: Manage dependency versions through gradle/libs.versions.toml.
Centralize common configuration: Keep shared Java toolchain and build configuration in the root build or convention plugins.
Separate build and execution: Use build for verification and bootRun for local development.
Use environment variables: Keep passwords and secrets outside source control.
Run tests before building: Ensure modules pass their tests before producing release artifacts.
Important
Gradle project paths depend on settings.gradle.kts, not directly on filesystem paths.

To verify the actual project paths configured in Enterprise360, run:


powershell
.\gradlew.bat projects
Recommendation: Keep this document as GRADLE_COMMANDS.md in the Enterprise360 root directory for easy reference across all microservices.