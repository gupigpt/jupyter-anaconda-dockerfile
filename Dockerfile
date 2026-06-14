# Dockerfile for Jupyter Notebook with Miniconda

# BASE IMAGE
# -----------------------------------------------------------------------------
# Every Dockerfile starts with FROM, which defines the starting point.
# We use the official Miniconda image (maintained by Anaconda).
# "latest" always pulls the most recent version.
# -----------------------------------------------------------------------------
FROM anaconda/miniconda:latest

# -----------------------------------------------------------------------------
# METADATA (optional but good practice)
# -----------------------------------------------------------------------------
# LABEL adds metadata to the image. This is purely informational.
# -----------------------------------------------------------------------------
LABEL maintainer="gupi"
LABEL description="Jupyter Notebook environment based on Miniconda"

# -----------------------------------------------------------------------------
# INSTALL JUPYTER
# -----------------------------------------------------------------------------
# RUN executes a shell command during the image build process.
# "conda install jupyter -y" installs Jupyter Notebook via conda.
# The "-y" flag automatically confirms all prompts (non-interactive mode).
# -----------------------------------------------------------------------------
RUN conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r && \
    conda install jupyter -y

# -----------------------------------------------------------------------------
# SET WORKING DIRECTORY
# -----------------------------------------------------------------------------
# WORKDIR sets the default directory inside the container.
# All subsequent commands and the final CMD will run from this path.
# This is also where the volume (your local folder) will be mounted.
# -----------------------------------------------------------------------------
WORKDIR /workspace

# -----------------------------------------------------------------------------
# EXPOSE PORT
# -----------------------------------------------------------------------------
# EXPOSE documents which port the container will listen on at runtime.
# Note: this does NOT actually publish the port — that is done with
# the -p flag when running: docker run -p 8888:8888 ...
# -----------------------------------------------------------------------------
EXPOSE 8888

# -----------------------------------------------------------------------------
# DEFAULT STARTUP COMMAND
# -----------------------------------------------------------------------------
# CMD defines the command that runs automatically when the container starts.
# It is written as a JSON array (called "exec form") — this is best practice
# as it avoids shell interpretation issues.
#
# Flags explained:
#   --ip=0.0.0.0       Listen on all network interfaces (required in Docker)
#   --port=8888        Port Jupyter runs on (must match EXPOSE and -p flag)
#   --no-browser       Don't try to open a browser (there is none in Docker)
#   --allow-root       Allow Jupyter to run as the root user (default in Docker)
#   --notebook-dir=... The directory Jupyter uses as its root file browser
#   -- No token, no password
# -----------------------------------------------------------------------------
CMD ["jupyter", "notebook", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--notebook-dir=/workspace", "--NotebookApp.token=''", "--NotebookApp.password=''"]


# =============================================================================
# HOW TO USE THIS DOCKERFILE
# =============================================================================
#
# -----------------------------------------------------------------------------
# STEP 1 — BUILD THE IMAGE (run once, or after editing this Dockerfile)
# -----------------------------------------------------------------------------
# Navigate to the folder containing this Dockerfile, then run:
#
#   docker build -t jupyter-conda .
#
#   -t jupyter-conda   Gives the image a name ("tag") so you can reference it easily
#   .                  Tells Docker to look for the Dockerfile in the current folder
#
# -----------------------------------------------------------------------------
# STEP 2 — CREATE AND START THE CONTAINER (run once to set it up)
# -----------------------------------------------------------------------------
# This command creates a new container from your image and starts it:
#
#   docker run -it --name jupyter-conda \
#     -p 8888:8888 \
#     -v /home/user/code/path/to/persistent/volume/:/workspace \
#     jupyter-conda
#
#   -it                          Interactive mode — keeps the terminal open
#   --name jupyter-conda         Gives the container a memorable name
#   -p 8888:8888                 Maps port 8888 on your machine to port 8888
#                                inside the container (host:container)
#   -v /path/to/dockerfile/:     Mounts your local folder into the container.
#      /workspace                Files saved in /workspace persist on your machine
#   jupyter-conda                The name of the image to use (from Step 1)
#
# After running this, Jupyter starts automatically. Look for a line like:
#   http://127.0.0.1:8888/tree?token=abc123...
# Copy that URL into your browser to open Jupyter Notebook.
#
# -----------------------------------------------------------------------------
# STEP 3 — STOP THE CONTAINER
# -----------------------------------------------------------------------------
# Press Ctrl+C in the terminal to stop Jupyter and the container.
# Your files in /home/code/python/ethical_hacking_udemy/kursmaterialien/ are safe — they are on your machine.
#
# Alternatively, from another terminal:
#   docker stop jupyter-conda
#
# -----------------------------------------------------------------------------
# STEP 4 — RESTART THE CONTAINER (use this every time after Step 3)
# -----------------------------------------------------------------------------
# Restart the existing container by typing:
#
#   docker (container) start jupyter-conda
#
# and access localhost:8888 directly or type:
#
#   docker (container) start -ai jupyter-conda
#
# and click on the URL in the container output.
#   -a   Attach to the container output (so you can see the Jupyter token)
#   -i   Interactive mode (so you can use Ctrl+C to stop it)
#
# -----------------------------------------------------------------------------
# USEFUL COMMANDS FOR REFERENCE
# -----------------------------------------------------------------------------
#
#   docker ps              Show all currently running containers
#   docker ps -a           Show all containers, including stopped ones
#   docker images          Show all locally available images
#   docker rm jupyter-conda        Delete the container (not the image)
#   docker rmi jupyter-conda       Delete the image
#   docker logs jupyter-conda      Show output/logs of a running container
#
# =============================================================================
 

