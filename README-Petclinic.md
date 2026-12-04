# Spring PetClinic – Docker Build & Push to JFrog Artifactory

This repo builds the Spring PetClinic app, packages it as a Docker image with GitHub Actions, and pushes the image to JFrog Artifactory.

## 1. Clone the repo

```bash
git clone https://github.com/<your-username>/spring-petclinic.git
cd spring-petclinic
```

Key files:

| File | Purpose |
|---|---|
| `Dockerfile` | Packages the built jar into a Java 17 runtime image |
| `.github/workflows/petclinic-docker.yml` | GitHub Actions workflow: build, test, push |
| `.mvn/settings.xml` | Routes Maven downloads through JFrog |

## 2. GitHub Actions workflow

The workflow runs automatically on every push or pull request to `main`, and can be started manually from the **Actions** tab (**Run workflow**).

It needs these settings under **Settings → Secrets and variables → Actions**:

| Type | Name | 
|---|---|---|
| Variable | `ARTIFACTORY_REGISTRY` |
| Variable | `ARTIFACTORY_DOCKER_REPO` | 
| Secret | `ARTIFACTORY_USER` | 
| Secret | `ARTIFACTORY_TOKEN` | 

## 3. Steps in `petclinic-docker.yml`

1. **Checkout** – pulls the source code onto the runner.
2. **Set up JDK 17** – installs Java and caches Maven dependencies.
3. **Build with Maven** – `./mvnw clean package` compiles, runs tests and creates the jar in `target/`.
4. **Build Docker image** – `docker build` creates `spring-petclinic` tagged with the short commit SHA and `latest`.
5. **Run container** – starts the image on port 8080.
6. **Smoke test** – waits for the app to start and checks the home and vets pages respond.
7. **Log in to Artifactory** – `docker login` using the token secret.
8. **Tag and push** – tags the image with the full JFrog path and runs `docker push` (skipped on pull requests).
9. **Clean up** – logs out, prints container logs and removes the container.

## 4. Push to JFrog Artifactory

Images are pushed to a **local Docker repository** in Artifactory:


- `<tag>` is the short commit SHA (e.g. `6cb62b5`) or `latest`.


## 5. Download and run the image

```bash
# Log in 
docker login 1234567.jfrog.io

# Pull the image
docker pull 12345678.jfrog.io/petclinic-images-docker-local/spring-petclinic:latest

# Run it
docker run -d -p 8080:8080 --name petclinic \
  12345678.jfrog.io/petclinic-images-docker-local/spring-petclinic:latest
```

Open **http://localhost:8080** 

> **Apple Silicon Macs:** , add `--platform linux/arm64` to the `pull` and `run` commands

Stop and remove the container:

```bash
docker rm -f petclinic
```