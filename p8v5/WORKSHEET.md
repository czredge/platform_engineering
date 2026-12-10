# Worksheet: serving AI models on Kubernetes

**Task:** serve the model through the golden path, make it survive its own loading time, and measure its queue.

1. Create the service with the golden path. What did you have to change from the template, and why?
2. Run the image through the gate. What does it refuse, and how do you fix it properly?
3. Deploy with liveness and readiness only. What happens while the model loads?
4. Add a startup probe with enough time. How long did loading take?
5. Send six requests at once. Explain the pattern in the times.
6. If you have a real model (Ollama, LM Studio, llama.cpp + GGUF), point a client at it with MODEL_URL and MODEL. What changed in memory and time?
