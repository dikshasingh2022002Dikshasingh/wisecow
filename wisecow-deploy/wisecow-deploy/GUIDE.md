# Wisecow: beginner end-to-end guide

AWS is NOT required. You need: a GitHub account, and a Linux server (VM) with a public IP.
Any provider works (AWS free tier EC2, Oracle Cloud free tier, DigitalOcean, a college lab VM...).
Ubuntu 22.04/24.04, 2 GB RAM is enough.

## 0. Put the code in your repo
1. Create a new PUBLIC repo on GitHub (e.g. `wisecow`). The task text says private in one place and public in another; the issue says public, so follow that.
2. Copy `wisecow.sh` from https://github.com/nyrahul/wisecow (or fork it, then add these files).
3. Add the files from this zip: Dockerfile, .dockerignore, k8s/, scripts/, .github/.
4. Edit `k8s/deployment.yaml`: replace YOUR_GITHUB_USERNAME (lowercase).

## 1. Test locally with Docker (optional but recommended)
    docker build -t wisecow .
    docker run -p 4499:4499 wisecow
    # open http://localhost:4499 -> you should see a cow

## 2. Create the server and install Kubernetes (k3s)
SSH into the VM, then (replace SERVER_IP with the public IP):
    curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="--tls-san SERVER_IP" sh -
    sudo kubectl get nodes          # should show Ready
k3s ships Traefik as the ingress controller, which is what k8s/ingress.yaml uses by default.
Open ports in the firewall / security group: 22, 80, 443, 6443 (6443 lets GitHub Actions reach the cluster).

## 3. Make the TLS certificate
Pick a hostname. With no domain, use nip.io: `wisecow.SERVER_IP.nip.io` (resolves to SERVER_IP automatically).
On the server (copy the repo there with `git clone`):
    sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config   # or: export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
    ./scripts/gen-tls.sh wisecow.SERVER_IP.nip.io
Put the same hostname in k8s/ingress.yaml (2 places), commit and push.
(Self-signed means the browser warns once. For a trusted cert, install cert-manager + Let's Encrypt and mention it in the interview as the production approach.)

## 4. Give GitHub Actions access to the cluster
On the server:
    sudo cat /etc/rancher/k3s/k3s.yaml | sed 's/127.0.0.1/SERVER_IP/' | base64 -w0
Copy the output. In GitHub: repo > Settings > Secrets and variables > Actions > New repository secret:
name `KUBE_CONFIG_B64`, value = that output.

## 5. Push and watch the pipeline
    git add . && git commit -m "Add wisecow CI/CD" && git push origin main
GitHub > Actions tab: job 1 builds and pushes the image to ghcr.io, job 2 deploys it.

## 6. Make the image pullable
GitHub profile > Packages > wisecow > Package settings > Change visibility > Public.
(Otherwise create an imagePullSecret.) Re-run the workflow if pods showed ImagePullBackOff.

## 7. Verify
    kubectl -n wisecow get pods,svc,ingress
    curl -k https://wisecow.SERVER_IP.nip.io      # -k because the cert is self-signed
Open the same URL in a browser: HTTPS with a cow. Take screenshots for your submission.

## 8. Submit
Repo is public; add the GitHub user the task asks for if required; send the repo link.
Add a README with screenshots of: Actions run green, `kubectl get pods`, the HTTPS page.

## Troubleshooting
- ImagePullBackOff: package not public, or wrong username in deployment.yaml.
- Deploy job can't connect: port 6443 closed, or `--tls-san SERVER_IP` missing at install.
- 404 from Traefik: hostname in the URL differs from the Ingress host.
- Pods CrashLoop: `kubectl -n wisecow logs deploy/wisecow`.

## Likely interview questions
Why a multi-stage vs single-stage image? Why non-root? What is a Service vs Ingress? How does TLS termination work? requests vs limits? What does `rollout status` do? How would you add cert-manager, HPA, or image scanning?
