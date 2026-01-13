[k8s_control]
k8s-control-practice ansible_host=${trimprefix(trimsuffix(control_ip, "/24"), "")} ansible_user=ubuntu

[k8s_workers]
k8s-worker-01-practice ansible_host=${trimprefix(trimsuffix(worker_01_ip, "/24"), "")} ansible_user=ubuntu
k8s-worker-02-practice ansible_host=${trimprefix(trimsuffix(worker_02_ip, "/24"), "")} ansible_user=ubuntu

[k8s_all:children]
k8s_control
k8s_workers

[k8s_all:vars]
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
