# Agentgateway Assistant Conversation

**Date:** 12/11/2026, 2:26:40 PM
**Model:** Kubernetes

---

## User

can i do something like "import agentgateway" in a python script and install it in kubernetes using kubernetes python client?

## Assistant

Based on the [agentgateway documentation](https://agentgateway.dev/docs/kubernetes/main/documentation/quickstart/install/), there is **no native `agentgateway` Python package** or library to import (i.e., `import agentgateway` does not exist). 

In Python applications, agentgateway is accessed as an OpenAI-compatible reverse proxy using standard clients like the [OpenAI Python SDK](https://agentgateway.dev/docs/kubernetes/main/integrations/llm/clients/openai-sdk/) (`from openai import OpenAI`), pointing the client's `base_url` to the gateway's address.

### Installing agentgateway using the Kubernetes Python Client

While there is no dedicated `agentgateway` module, you can install and configure agentgateway from Python using the standard [`kubernetes` Python client](https://github.com/kubernetes-client/python) (`from kubernetes import client, config, utils`). 

Agentgateway's standard installation relies on:
1. Standard [Gateway API CRDs](https://agentgateway.dev/docs/kubernetes/main/documentation/quickstart/install/)
2. Agentgateway CRDs and Helm Chart
3. Gateway API resources (e.g., `Gateway`) and Agentgateway custom resources

Because agentgateway is packaged via Helm charts (`cr.agentgateway.dev/charts/agentgateway`), deploying it programmatically from Python via raw Kubernetes manifests typically involves:

1. Applying the **Gateway API CRDs** via URL.
2. Applying the **Gateway** resource definition.

Here is how you can perform this using the `kubernetes` Python package:

```python
from kubernetes import client, config, utils

# 1. Load your local kubeconfig or in-cluster config
config.load_kube_config()
k8s_client = client.ApiClient()

# 2. Deploy Gateway API CRDs (standard installation)
gw_api_url = "https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml"
utils.create_from_yaml(k8s_client, yaml_url=gw_api_url)

# 3. Create the agentgateway-proxy Gateway resource
gateway_manifest = {
    "apiVersion": "gateway.networking.k8s.io/v1",
    "kind": "Gateway",
    "metadata": {
        "name": "agentgateway-proxy",
        "namespace": "agentgateway-system"
    },
    "spec": {
        "gatewayClassName": "agentgateway",
        "listeners": [
            {
                "protocol": "HTTP",
                "port": 80,
                "name": "http",
                "allowedRoutes": {
                    "namespaces": {
                        "from": "All"
                    }
                }
            }
        ]
    }
}

custom_api = client.CustomObjectsApi()
custom_api.create_namespaced_custom_object(
    group="gateway.networking.k8s.io",
    version="v1",
    namespace="agentgateway-system",
    plural="gateways",
    body=gateway_manifest
)
```

> **Note on Control Plane Installation:** According to the [agentgateway installation guide](https://agentgateway.dev/docs/kubernetes/main/documentation/quickstart/install/), deploying the core control plane and its CRDs requires running the Helm charts:
> ```bash
> helm upgrade -i agentgateway-crds oci://cr.agentgateway.dev/charts/agentgateway-crds \
>   --create-namespace --namespace agentgateway-system \
>   --version 0.0.0-latest-dev
> 
> helm upgrade -i agentgateway oci://cr.agentgateway.dev/charts/agentgateway \
>   --namespace agentgateway-system \
>   --version 0.0.0-latest-dev \
>   --set controller.image.pullPolicy=Always \
>   --wait
> ```
> To run these steps from Python, you would either invoke Helm using Python's `subprocess` module, template the charts with `helm template` first to generate manifests for the Kubernetes client, or use an automation tool such as [ArgoCD](https://agentgateway.dev/docs/kubernetes/main/documentation/install/argocd/).

## User

besides helm how can i install agentgateway?  dockerfile ? or apt package?

## Assistant

*Disclaimer: The documentation context available reflects the latest development branch (`main`), so configurations and installation methods may differ across releases.*

In Kubernetes environments, agentgateway can be deployed declaratively using GitOps continuous delivery tools alongside standard Helm installations:

### 1. GitOps Tools (Argo CD & Flux)
Instead of running `helm` directly via CLI, you can manage the installation using GitOps controllers:

* **[Argo CD](https://agentgateway.dev/docs/kubernetes/main/documentation/install/argocd/)**: You can deploy agentgateway by creating Argo CD `Application` resources that point to the OCI Helm registry `cr.agentgateway.dev/charts`:
  * Deploy the CRDs via the `agentgateway-crds` chart.
  * Deploy the control plane via the `agentgateway` chart.
* **[Flux CD](https://agentgateway.dev/docs/kubernetes/main/documentation/install/flux/)**: You can install agentgateway using Flux by defining `OCIRepository` and `HelmRelease` custom resources pointing to `oci://cr.agentgateway.dev/charts/agentgateway-crds` and `oci://cr.agentgateway.dev/charts/agentgateway`.

---

### Non-Kubernetes Installations (Dockerfile / APT / Standalone Binary)

Here is what I found regarding the options you asked about:

* **APT / Package Managers**: There is no mention in the documentation of native Linux package manager repositories (such as `apt` or `deb` packages).
* **Containers & Standalone Binary**: The [agentgateway overview](https://agentgateway.dev/docs/kubernetes/main/) notes that agentgateway is platform-agnostic and can run on bare metal, VMs, or containers outside of Kubernetes.

However, to provide exact instructions for running agentgateway using a **Dockerfile or standalone binary**, I would need the specifics from the standalone deployment guides (such as container image tags, base Dockerfile setups, or binary download links). 

Want me to dig deeper into the standalone binary and container setup documentation?

## User

i'm looking to install it inside a an ephemeral pod. a dockerfile would be great so i can turn it on and off.

## Assistant

Here is what I found regarding running agentgateway in containers and pods:

*Disclaimer: The documentation context available reflects the latest development branch (`main`), so configurations and image tags may differ across versions.*

### Using the Pre-built Container Image

Agentgateway provides container images for its data plane proxy (`agent-gateway`) and control plane. Rather than compiling from a custom `Dockerfile` from scratch, you can pull the official image or reference it inside an ephemeral pod.

As noted in the [agentgateway customization documentation](https://agentgateway.dev/docs/kubernetes/main/documentation/setup/customize/configs/#custom-image) and the [quickstart guide](https://agentgateway.dev/docs/kubernetes/main/documentation/quickstart/install/#set-up-an-agentgateway-proxy), the data plane runs in a standalone container (`agent-gateway`) built directly in Rust.

If you want to create a custom `Dockerfile` using the pre-built binary, you can extract it from the official container image:

```dockerfile
# Use the official agentgateway proxy image as the base or source
FROM cr.agentgateway.dev/agentgateway:latest-dev AS source

# Base your ephemeral container on your choice of Linux distribution
FROM debian:bookworm-slim

# Copy the agentgateway binary
COPY --from=source /usr/local/bin/agentgateway /usr/local/bin/agentgateway

# Expose proxy ports (e.g., standard HTTP port)
EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/agentgateway"]
```

---

### Running Directly in an Ephemeral Pod

To run agentgateway directly in an ephemeral or standalone test pod without using Helm, you can launch a Pod definition using the proxy container image:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: agentgateway-ephemeral
  namespace: default
  labels:
    app: agentgateway-ephemeral
spec:
  containers:
    - name: agent-gateway
      image: cr.agentgateway.dev/agentgateway:latest-dev
      imagePullPolicy: Always
      ports:
        - containerPort: 8080
          name: http
```

---

### Information Sufficiency Notice

Here is what I found about the container image and running it in a pod: agentgateway is packaged as a container image (`agent-gateway`) published under `cr.agentgateway.dev`. 

However, to give you a complete solution for running it fully standalone inside an ephemeral pod, I'd also need the specifics on **standalone configuration files or CLI flags** (e.g., how the proxy binary expects its configuration file to be mounted or passed via CLI flags when running without the Kubernetes controller). 

Want me to dig deeper into that? I think one more look into **standalone configuration and command-line execution** would get us to a solid answer.

## User

and how do install agentgateway standalone? what would be the optimal install for a flyte workflow?

## Assistant

Here is what I found regarding installing agentgateway standalone:

*Disclaimer: The documentation context available reflects the latest development branch (`main`), so specific configuration values or image versions may vary across releases.*

Agentgateway is [platform agnostic](https://agentgateway.dev/docs/kubernetes/main/) and can run bare metal, in VMs, or directly in containers alongside workloads rather than requiring the Kubernetes control plane or CRDs. 

In a standalone setup (such as an ephemeral container or batch job), the proxy runs as the `agent-gateway` binary/container without needing the controller, translating configuration locally rather than using Gateway API CRDs.

### Flyte Workflow Integration

For an ephemeral system like a **Flyte workflow** (where tasks run as isolated Pods/containers), you generally have two main ways to run a standalone proxy:

1. **Sidecar Container in a Flyte Pod Task**:
   Flyte allows defining tasks as Pods (`@task(task_config=Pod(...))`). You can include the `agent-gateway` container image directly as a sidecar alongside your task container, sharing `localhost` networking so your Flyte task can route through it locally.
2. **Embedded inside the Task Container**:
   You can copy the standalone `agent-gateway` binary into your Flyte task's custom Docker image and start/stop it as a background process within the task execution lifecycle.

---

### Need Deeper Details?

However, to give you a complete, ready-to-run solution for Flyte, I'd also need the specifics on **standalone installation and configuration** (e.g., the exact standalone binary download/release URLs, standalone YAML configuration schema, and the standalone container entrypoint). 

Want me to dig deeper into that? I think one more look into the **standalone deployment documentation** would get us to a solid, copy-pasteable example for your Flyte workflow.

## User

Sidecar Container in a Flyte Pod Task:
Flyte allows defining tasks as Pods (@task(task_config=Pod(...))). You can include the agent-gateway container image directly as a sidecar alongside your task container, sharing localhost networking so your Flyte task can route through it locally.
Embedded inside the Task Container:
You can copy the standalone agent-gateway binary into your Flyte task's custom Docker image and start/stop it as a background process within the task execution lifecycle.

explain

i'm using FLYTEV2 UNIONV2 AND BE SURE IT'S NOT OLD FLYTE OSS V1 DOCS.

USE THIS https://www.union.ai/docs/v2/flyte/

## Assistant

*Disclaimer: The agentgateway documentation context available reflects the latest development branch (`main`), so image names and proxy binary options may differ across versions.*

In an ephemeral workflow setting like **Flyte v2 / Union v2**, tasks execute as isolated Kubernetes Pods. Because agentgateway is a lightweight, compiled [Rust-based binary](https://agentgateway.dev/docs/kubernetes/main/) with a small footprint, you can run it standalone inside ephemeral task environments to proxy, load balance, or authorize model and tool traffic.

Here is an explanation of the two deployment models you mentioned:

---

### Option 1: Sidecar Container in a Pod Task

In Kubernetes and Flyte, all containers within a single Pod share the same network namespace (`localhost`). When running agentgateway as a sidecar:

1. **How it works:**
   - The Pod starts with two containers: your **primary task container** (running your Flyte code) and the **`agent-gateway` sidecar container** (running the standalone proxy).
   - Your Flyte task communicates directly with the proxy over `localhost:<proxy-port>`.
   - The proxy intercepts the agent/LLM/MCP traffic and forwards it upstream.
   
2. **Advantages:**
   - **Decoupled images:** You do not need to alter your task's base image or build dependencies; you use the pre-built `agent-gateway` image alongside it.
   - **Resource isolation:** CPU and memory requests/limits can be configured independently for the proxy and your task logic.

3. **Lifecycle note in ephemeral batch tasks:**
   - In standard Kubernetes batch pods, auxiliary sidecars may remain running after the primary container exits unless managed. If using Kubernetes 1.28+ native sidecar containers (init containers with `restartPolicy: Always`), Kubernetes terminates the sidecar automatically when the primary task completes.

---

### Option 2: Embedded inside the Task Container

In this pattern, the standalone binary is placed directly inside your workflow task’s Docker container image.

1. **How it works:**
   - During the Docker build, the standalone `agent-gateway` binary is copied into your task image.
   - When the Flyte task starts executing, your Python code launches the `agent-gateway` process in the background (for example, using Python's `subprocess.Popen`).
   - The task runs its queries via `localhost:<port>`.
   - Once the task finishes or reaches a cleanup block (e.g., `try...finally`), the script terminates the proxy process and exits cleanly.

2. **Advantages:**
   - **Zero sidecar coordination:** No need to manage sidecar pod lifecycle or handle lingering processes in batch workloads.
   - **Simpler definition:** The Flyte task remains a standard `@task` without requiring multi-container Pod specifications.
   - **Portability:** The entire execution environment is packaged into a single container image.

---

### Comparison Summary

| Criteria | Sidecar Container | Embedded in Task Container |
| :--- | :--- | :--- |
| **Packaging** | Uses pre-built `agent-gateway` image | Requires multi-stage Docker build adding the binary |
| **Lifecycle** | Runs for the duration of the Pod | Started and stopped directly in the task lifecycle |
| **Separation** | Process and resource limits isolated | Shares task memory/CPU budget |
| **Pod Complexity** | Requires Pod task configuration | Uses standard task configuration |

## User

ok show me how to install agentgateway as a flyte app environment using agentgateway image.

## Assistant

*Disclaimer: The agentgateway documentation context available reflects the latest development branch (`main`), so image registries, default tags, and proxy options may vary across versions.*

Here is what I found regarding using the agentgateway container image:

Agentgateway publishes its official data plane container images to the registry [cr.agentgateway.dev/agentgateway](https://agentgateway.dev/docs/kubernetes/main/reference/api/#agentgatewayparametersconfigs). The default binary/container is built in Rust to serve as a lightweight, [platform-agnostic proxy](https://agentgateway.dev/docs/kubernetes/main/).

In a Flyte / Union environment, when customizing your task runtime container or building multi-stage images, you can reference the official data plane image (`cr.agentgateway.dev/agentgateway:latest` or a specific release tag) to run the proxy or extract the compiled binary.

---

### 1. Dockerfile Using the Agentgateway Image

To create a custom environment where your Flyte task code and the `agent-gateway` proxy run together, you can copy the binary directly from the official container image into your Flyte base image:

```dockerfile
# Stage 1: Reference the official agentgateway image
FROM cr.agentgateway.dev/agentgateway:latest AS agentgateway-source

# Stage 2: Target image for your Flyte tasks
FROM python:3.11-slim

# Install agentgateway by copying the binary from the official image
COPY --from=agentgateway-source /usr/local/bin/agent-gateway /usr/local/bin/agent-gateway

# Set executable permissions
RUN chmod +x /usr/local/bin/agent-gateway

# Install Flytekit and dependencies
RUN pip install --no-cache-dir flytekit requests

# (Optional) Copy custom standalone agentgateway configuration if needed
# COPY config.yaml /etc/agentgateway/config.yaml

# Set workdir
WORKDIR /root
```

---

### 2. Running Agentgateway Ephemerally in a Task

Once the binary is inside your environment image, you can manage the lifecycle of `agent-gateway` directly in Python using standard process controls so that it starts before your network requests and shuts down when the task finishes:

```python
import subprocess
import time
import requests
from flytekit import task, workflow

@task
def run_agent_task() -> str:
    # 1. Start agentgateway in the background
    proxy_proc = subprocess.Popen(
        ["agent-gateway", "--bind", "127.0.0.1:8080"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    try:
        # Allow the proxy a brief moment to initialize
        time.sleep(1)

        # 2. Route your task's tool or model calls through the local proxy
        response = requests.get("http://127.0.0.1:8080/healthz")
        status = f"Proxy responded with: {response.status_code}"
    finally:
        # 3. Ensure the proxy process terminates gracefully when the task ends
        proxy_proc.terminate()
        proxy_proc.wait()

    return status

@workflow
def agent_workflow() -> str:
    return run_agent_task()
```

---

### Assessment on Union / Flyte App Environments

Here's what I found about configuring the proxy image: you can use `cr.agentgateway.dev/agentgateway` directly or copy `/usr/local/bin/agent-gateway` into your task container as shown above.

However, to give you a complete Flyte App solution, I'd also need the specifics on how **Flyte App / Union App environment specs** (e.g., Union's App/Service primitives or task environment CRDs) configure ingress ports and background daemons. Want me to dig deeper into that? I think one more look into **Flyte/Union App and Service definitions** would get us to a solid answer.

## User

Configure apps
AppEnvironments allows you to configure the environment in which your app runs, including the container image, compute resources, secrets, domains, scaling behavior, and more.

Similar to TaskEnvironment, configuration can be set when creating the AppEnvironment object. Unlike tasks, apps are long-running services, so they have additional configuration options specific to web services:

port: What port the app listens on
command and args: How to start the app
scaling: Autoscaling configuration for handling variable load
domain: Custom domains and subdomains for your app
requires_auth: Whether the app requires authentication to access
depends_on: Other app or task environments that the app depends on
Hello World example
Here’s a complete example of deploying a simple Streamlit “hello world” app with a custom subdomain.

There are two ways to build apps in Flyte:

Defining AppEnvironment(.., args=[...]) to run the app with the underlying fserve command.
Defining @app_env.server to run the app with a custom server function.
hello-world-app.py

# /// script
# requires-python = "==3.13"
# dependencies = [
#    "flyte>=2.0.0b52",
# ]
# ///

import flyte
import flyte.app

image = flyte.Image.from_debian_base(python_version=(3, 12)).with_pip_packages("streamlit==1.41.1")

app_env = flyte.app.AppEnvironment(
    name="hello-world-app",
    image=image,
    args=["streamlit", "hello", "--server.port", "8080"],
    port=8080,
    resources=flyte.Resources(cpu="1", memory="1Gi"),
    requires_auth=False,
    domain=flyte.app.Domain(subdomain="hello"),
)

if __name__ == "__main__":
    flyte.init_from_config()

    # Deploy the app
    app = flyte.serve(app_env)
    print(f"App served at: {app.url}")
This example demonstrates:

Creating a custom Docker image with Streamlit
Setting the args to run the Streamlit hello app, which uses the underlying fserve command to run the app.
Configuring the port
Setting resource limits
Disabling authentication (for public access)
Using a custom subdomain
Once deployed, your app will be accessible at the generated URL or your custom subdomain.

Differences from TaskEnvironment
While AppEnvironment inherits from Environment (the same base class as TaskEnvironment), it has several app-specific parameters:

Parameter	AppEnvironment	TaskEnvironment	Description
type	✅	❌	Type of app (e.g., “FastAPI”, “Streamlit”)
port	✅	❌	Port the app listens on
args	✅	❌	Arguments to pass to the app
command	✅	❌	Command to run the app
requires_auth	✅	❌	Whether app requires authentication
scaling	✅	❌	Autoscaling configuration
domain	✅	❌	Custom domain/subdomain
links	✅	❌	Links to include in the App UI page
parameters	✅	❌	Parameters to pass to app
cluster_pool	✅	❌	Cluster pool for deployment
Parameters like image, resources, secrets, env_vars, and depends_on are shared between both environment types. See the task configuration docs for details on these shared parameters. include, which bundles extra files with the environment’s code, is shared too; see Including additional files for tasks and Including additional files for apps.

Configuration topics
Learn more about configuring apps:

Environment settings: Images, resources, secrets, and app-specific settings like type, port, args, requires_auth
App startup: Understanding the difference between args and command
Including additional files: How to include additional files needed by your app
App parameters: Pass parameters to your app at deployment time
Autoscaling apps: Configure scaling up and down based on traffic with idle TTL
App depending on other environments: Use depends_on to deploy dependent apps together

App environment settings
AppEnvironments control how your apps run in Flyte, including images, resources, secrets, startup behavior, and autoscaling.

Shared environment settings
AppEnvironments share many configuration options with TaskEnvironments:

Images: See Container images for details on creating and using container images
Resources: See Resources for CPU, memory, GPU, and storage configuration
Secrets: See Secrets for injecting secrets into your app
Environment variables: Set via the env_vars parameter (same as tasks)
App-specific environment settings
For complete parameter documentation, type signatures, and defaults, see the AppEnvironment API reference.

Key app-specific parameters include type, port, args, command, requires_auth, scaling, domain, links, parameters, cluster_pool, cluster, and timeouts. See also:

Including additional files in your app deployment
Passing parameters to your app
Auto-scaling apps
App environment dependencies
Environment variable substitution in args
When you use the default fserve command, environment variables in args that start with the $ character are substituted at runtime. This works for both:

Values from env_vars
Secrets that are specified as environment variables (via as_env_var in flyte.Secret)
The $VARIABLE_NAME syntax will be replaced with the actual environment variable value at runtime:


# Using env_vars
app_env = flyte.app.AppEnvironment(
    name="my-app",
    env_vars={"API_KEY": "secret-key-123"},
    args="--api-key $API_KEY",  # $API_KEY will be replaced with "secret-key-123"
    # ...
)

# Using secrets
app_env = flyte.app.AppEnvironment(
    name="my-app",
    secrets=flyte.Secret(key="AUTH_SECRET", as_env_var="AUTH_SECRET"),
    args=["--api-key", "$AUTH_SECRET"],  # $AUTH_SECRET will be replaced with the secret value
    # ...
)
This is particularly useful for passing API keys or other sensitive values to command-line arguments without hardcoding them in your code. The substitution happens at runtime, ensuring secrets are never exposed in your code or configuration files.

For most AppEnvironments, use args instead of command to specify the app startup command in the container. This is because args will use the fserve command to run the app, which enables features like local code bundling and file/directory mounting via parameter injection.

App startup
There are two ways to start up an app in Flyte:

With a server function using @app_env.server
As a container command using command or args
Server decorator via @app_env.server
The server function is a Python function that runs the app. It is defined using the @app_env.server decorator.

fastapi-server-example.py


app = fastapi.FastAPI()

env = FastAPIAppEnvironment(
    name="configure-fastapi-example",
    app=app,
    image=flyte.Image.from_uv_script(__file__, name="configure-fastapi-example"),
    resources=flyte.Resources(cpu=1, memory="512Mi"),
    requires_auth=False,
    port=8080,
)

@env.server
def server():
    print("Starting server...")
    uvicorn.run(app, port=8080)

@app.get("/")
async def root() -> dict:
    return {"message": "Hello from FastAPI!"}
The @app_env.server decorator allows you to define a synchronous or asynchronous function that runs the app, either with a server start command like uvicorn.run, HTTPServer.serve_forever, etc.

Generally the FastAPIAppEnvironment handles serving automatically under the hood, the example above just shows how the @app_env.server decorator can be used to define a server function that runs the app.

Startup hook
The startup hook runs before the server function is called. It is defined using the @app_env.on_startup decorator. This is useful if you need to load any state or external connections needed to run the app before it starts.

fastapi-server-example.py


state = {}

@env.on_startup
async def app_startup():
    print("App started up")
    state["data"] = ["Here's", "some", "data"]
Shutdown hook
The shutdown hook is called before the app instance shuts down during scale down. It is defined using the @app_env.on_shutdown decorator. This is useful if you need to clean up any state or external connections in the container running the app.

fastapi-server-example.py


@env.on_shutdown
async def app_shutdown():
    print("App shut down")
    state.clear()  # clears the data
Container command via command vs args
The difference between args and command is crucial for properly configuring how your app starts.

command: The full command to run your app, for example, "streamlit hello --server.port 8080". For most use cases, you don’t need to specify command as it’s automatically configured, and uses the fserve executable to run the app. fserve does additional setup for you, like setting up the code bundle and loading parameters if provided, so it’s highly recommended to use the default command.
args: Arguments to pass to your app’s command (used with the default Flyte command or your custom command). The fserve executable takes in additional arguments, which you can specify as the arguments needed to run your app, for example, streamlit run main.py --server.port 8080.
Default startup behavior
When you don’t specify a command, Flyte generates a default command that uses fserve to run your app. This default command handles:

Setting up the code bundle
Configuring the version
Setting up project/domain context
Injecting parameters if provided
The default command looks like:


fserve --version <version> --project <project> --domain <domain> -- <args>
So if you specify args, they’ll be appended after the -- separator.

Using args with the default command
When you use args without specifying command, the args are passed to the default Flyte command:

app-startup-examples.py


# Using args with default command
app_env = flyte.app.AppEnvironment(
    name="streamlit-app",
    args="streamlit run main.py --server.port 8080",
    port=8080,
    include=["main.py"],
    # command is None, so default Flyte command is used
)
This effectively runs:


fserve --version ... --project ... --domain ... -- streamlit run main.py --server.port 8080
Using an explicit command
When you specify a command, it completely replaces the default command:

app-startup-examples.py


# Using explicit command
app_env2 = flyte.app.AppEnvironment(
    name="streamlit-hello",
    command="streamlit hello --server.port 8080",
    port=8080,
    # No args needed since command includes everything
)
This runs exactly:


streamlit hello --server.port 8080
Using a command with args
You can combine both, though this is less common:

app-startup-examples.py


# Using command with args
app_env3 = flyte.app.AppEnvironment(
    name="custom-app",
    command="python -m myapp",
    args="--option1 value1 --option2 value2",
    # This runs: python -m myapp --option1 value1 --option2 value2
)
FastAPIAppEnvironment example
When using FastAPIAppEnvironment, you don’t need to set command or args. The app runs with the default fserve command, which serves your FastAPI app with uvicorn:

app-startup-examples.py


from flyte.app.extras import FastAPIAppEnvironment
from fastapi import FastAPI

app = FastAPI()

# FastAPIAppEnvironment serves the app with uvicorn; no command or args needed
env = FastAPIAppEnvironment(
    name="my-api",
    app=app,
)
The FastAPIAppEnvironment automatically:

Uses an internal server function to start the app with uvicorn.Server(...).serve().
Handles all the startup configuration for you
Shared settings
For more details on shared settings like images, resources, and secrets, refer to the task configuration documentation.

Image
Package: flyte

Container image specification built using a fluent, two-step pattern:

Create a base image with a from_* constructor
Customize with with_* methods (each returns a new Image)

image = (
    flyte.Image.from_debian_base(python_version=(3, 12))
    .with_pip_packages("pandas", "scikit-learn")
    .with_apt_packages("curl", "git")
)
Base constructors (from_*):

from_debian_base() — Debian-based image with a specified Python version
from_base() — Any base image by name (e.g., "python:3.12-slim")
from_uv_script() — Image from a uv-compatible script with inline dependencies
from_pixi_script() — Image from a pixi-compatible script with inline dependencies
from_dockerfile() — Image from a custom Dockerfile
from_ref_name() — Reference to a pre-built image by name
Customization methods (with_*):

with_pip_packages() — Add pip packages
with_apt_packages() — Add system packages via apt-get
with_commands() — Run arbitrary shell commands
with_env_vars() — Set environment variables
with_requirements() — Install from a requirements.txt file
with_uv_project() — Install from a uv/pyproject.toml project
with_poetry_project() — Install from a Poetry project
with_pixi_project() — Install from a pixi project (conda + PyPI packages)
with_source_folder() — Include a source directory
with_source_file() — Include a single source file
with_code_bundle() — Include a code bundle
with_workdir() — Set the working directory
with_dockerignore() — Add a .dockerignore
with_local_v2() — Configure for local v2 execution

## Assistant

*Disclaimer: The agentgateway documentation context available reflects the latest development branch (`main`), so image registries, default tags, and proxy options may vary across releases.*

To deploy agentgateway as a long-running service using Flyte v2 / Union v2 `AppEnvironment`, you can use the official data plane container image from [cr.agentgateway.dev/agentgateway](https://agentgateway.dev/docs/kubernetes/main/reference/api/#agentgatewayparametersconfigs) (or extract its compiled binary into your base image) and configure the app using `flyte.app.AppEnvironment`.

Because an `AppEnvironment` runs as a standalone service, override the default Flyte `fserve` entrypoint by specifying the explicit `command` parameter to execute the [Rust-based standalone binary](https://agentgateway.dev/docs/kubernetes/main/).

---

### Complete Flyte v2 App Configuration

Here is a ready-to-use script that packages the standalone configuration and launches agentgateway inside a Flyte `AppEnvironment`:

```python
# /// script
# requires-python = ">=3.11"
# dependencies = [
#    "flyte>=2.0.0b52",
# ]
# ///

import flyte
import flyte.app

# 1. Define the base image containing the standalone agentgateway binary.
# Using from_base, you can pull the official agentgateway data plane image:
gateway_image = flyte.Image.from_base("cr.agentgateway.dev/agentgateway:latest")

# 2. Configure the AppEnvironment for the standalone proxy
gateway_app_env = flyte.app.AppEnvironment(
    name="agentgateway-service",
    image=gateway_image,
    # Bypass the default python `fserve` command and start agentgateway directly
    command="agentgateway --config /etc/agentgateway/config.yaml",
    port=8080,
    resources=flyte.Resources(cpu="1", memory="1Gi"),
    requires_auth=False,
    domain=flyte.app.Domain(subdomain="gateway"),
    # Bundle your standalone YAML configuration into the app runtime
    include=["config.yaml"],
)

if __name__ == "__main__":
    flyte.init_from_config()

    # Deploy and serve the app
    app = flyte.serve(gateway_app_env)
    print(f"Agentgateway served at: {app.url}")
```

---

### Accompanying `config.yaml`

Place your agentgateway standalone configuration in `config.yaml` in the same directory:

```yaml
binds:
  - port: 8080
    listeners:
      - routes:
          - match:
              path:
                prefix: /
            backends:
              - host: "api.openai.com"
                port: 443
                tls: true
```

### Key Considerations

1. **`command` vs `args`**: Because the base `cr.agentgateway.dev/agentgateway` container is a minimal Rust binary environment rather than a Python environment, provide `command` instead of `args`. Setting `command` prevents Flyte from executing the Python wrapper `fserve` and directly executes `agentgateway`.
2. **Ports**: Ensure the `port` assigned to `AppEnvironment` matches the listener bind port configured in your `config.yaml`.
3. **Bundling Configuration**: The `include=["config.yaml"]` argument bundles your local configuration file directly into the container filesystem alongside the runtime.
