# Hello World.

![UI](./assets/llam-ui.png)


Is everything ok? 
Now let's open a magic window to chat with our robot!

```bash
kubectl port-forward --address 0.0.0.0 pod/tiny-gguf -n kserve-test 8080:8080 > /dev/null 2>&1 &
```{{exec}}
    
- CLICK the Traffic or Ports button at the top of your Killercoda screen  
- TYPE 8080, and click the link to open your robot chat window!    

  
[CLick and open the Chat]({{TRAFFIC_HOST1_8080}})   
  

## Build a RAG    
  
Let's skip the theory and build a RAG that answers kubernetes question
This txt file will be our document. Feel free to add your own documents to /rag-app/documents  
  
```txt
mkdir -p /root/rag-app/documents

cat <<'EOF' > /root/rag-app/documents/kubernetes-basics.txt
Kubernetes Basics

Kubernetes is an open-source container orchestration platform that automates the deployment, scaling, and management of containerized applications. It was originally designed by Google and is now maintained by the Cloud Native Computing Foundation.

Key Concepts:
- Pods: The smallest deployable units in Kubernetes
- Services: Stable network endpoints for pods
- Deployments: Manage replica sets and rolling updates
- Namespaces: Virtual clusters within a physical cluster
- ConfigMaps: Store configuration data
- Secrets: Store sensitive data

Kubernetes provides features like:
- Automatic scaling
- Self-healing
- Service discovery
- Load balancing
- Rolling updates
- Resource management
EOF
```{{exec}}  

  
This is a Python Script that will use the deployed LLM to make HTTP prompts
It's a RAG.  
  
```bash
cat <<'EOF' > /root/rag-app/rag.py
#!/usr/bin/env python3
import requests
import json
import re
from collections import Counter
import math

def simple_tokenize(text):
    """Simple tokenization"""
    return re.findall(r'\b\w+\b', text.lower())

def calculate_tf_idf(query, document):
    """Calculate TF-IDF score for query against document"""
    query_tokens = simple_tokenize(query)
    doc_tokens = simple_tokenize(document)
    
    if not query_tokens or not doc_tokens:
        return 0
    
    # Calculate term frequency
    doc_token_count = Counter(doc_tokens)
    tf_score = 0
    for term in query_tokens:
        if term in doc_tokens:
            tf = doc_token_count[term] / len(doc_tokens)
            tf_score += tf
    
    return tf_score

def get_llm_response(prompt):
    """Get response from llama.cpp server via port-forward"""
    url = "http://localhost:8080/v1/chat/completions"
    payload = {
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": 512
    }
    try:
        response = requests.post(url, json=payload, timeout=60)
        response.raise_for_status()
        return response.json()["choices"][0]["message"]["content"].strip()
    except Exception as e:
        return f"Error: {str(e)}"

def answer_question(question, documents):
    """Answer a question using RAG"""
    # Find most relevant document
    scores = {}
    for filename, content in documents.items():
        score = calculate_tf_idf(question, content)
        scores[filename] = score
    
    # Get the most relevant document
    best_doc = max(scores.items(), key=lambda x: x[1])
    
    if best_doc[1] > 0:
        context = best_doc[1]
        prompt = f"""Based on the following context about Kubernetes, answer the question: {question}

Context:
{context}

Answer the question based on the provided context."""
    else:
        prompt = f"Answer this question: {question}"
    
    response = get_llm_response(prompt)
    return response

# Load documents
documents = {}
with open('/root/rag-app/documents/kubernetes-basics.txt', 'r') as f:
    documents['kubernetes-basics.txt'] = f.read()

# Test the RAG system
print("🤖 Kubernetes RAG Assistant")
print("Ask questions about Kubernetes!")

while True:
    question = input("\nEnter your question (or 'quit' to exit): ")
    if question.lower() == 'quit':
        break
    
    answer = answer_question(question, documents)
    print(f"\nAnswer: {answer}")
EOF

chmod +x /root/rag-app/rag.py && cd /root/rag-app/rag.py
```{{exec}}
  
Now run it with
    
```python
python3 rag.py
```
