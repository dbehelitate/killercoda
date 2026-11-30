# Hello World.

![UI](./assets/llam-ui.png)


Is everything ok? 
Now let's open a magic window to chat with our robot!

```bash
kubectl port-forward --address 0.0.0.0 pod/tiny-gguf -n kserve-test 8080:8080 > /dev/null 2>&1 &
```{{exec}}
  
[CLick and open the Chat]({{TRAFFIC_HOST1_8080}})

OR
- CLICK the Traffic or Ports button at the top of your Killercoda screen  
- TYPE 8080, and click the link to open your robot chat window!  

When done delete and let's go forward.

```bash
kubectl delete pod tiny-gguf -n kserve-test
```{{exec}}
