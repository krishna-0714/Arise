# Use the official Python 3.11 image
FROM python:3.11-slim

# Hugging Face Spaces require running as a non-root user
RUN useradd -m -u 1000 user
USER user
ENV PATH="/home/user/.local/bin:$PATH"

# Set the working directory
WORKDIR /app

# Copy the requirements file and install dependencies
COPY --chown=user requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt
RUN pip install --no-cache-dir --user "fastapi[standard]"

# Copy the rest of the application code
COPY --chown=user . .

# Expose port 7860 (This is strictly required by Hugging Face Spaces)
EXPOSE 7860

# Command to run the FastApi production server on port 7860
CMD ["fastapi", "run", "main.py", "--host", "0.0.0.0", "--port", "7860"]
