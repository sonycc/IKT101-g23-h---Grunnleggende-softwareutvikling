FROM python:3.10-bullseye

# Setup Python virtual environment
ENV VIRTUAL_ENV=/opt/venv
RUN python -m venv $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

# Install Python packages
RUN python -m pip install --upgrade pip && pip install \
    cmake \
    faker \
    flask \
    flask-restful \
    jsonschema \
    pexpect \
    pytest \
    pytest-repeat \
    pytest-xdist \
    requests \
    sqlalchemy

ARG ASSIGNMENT
ENV ASSIGNMENT=$ASSIGNMENT
RUN test -n "$ASSIGNMENT" || (echo "Assignment number is not set." && false)

ARG CFLAGS="-fdiagnostics-color=always"
ARG CXXFLAGS="$CFLAGS"

WORKDIR /app

COPY *.py ./
COPY solutions solutions
RUN find -name CMakeLists.txt -exec sed -i 's/cmake_minimum_required.*/cmake_minimum_required(VERSION 3.18)/' "{}" \;
ARG TIMESTAMP

RUN find solutions -maxdepth 1 -type d -name "assignment_$ASSIGNMENT*" | \
    xargs --verbose -I{} sh -c "cd {} && mkdir build && cd build && cmake -Wno-dev .. && make -j 4" \;

ENTRYPOINT ["py.test",  "--verbose",  "--color=yes"]
