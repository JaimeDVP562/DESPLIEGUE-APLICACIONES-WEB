terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "6.18.0"
    }
  }
}
provider "aws" {
  region = "us-east-1"
}

// Creamos el grupo de seguridad SSH
resource "aws_security_group" "ssh" {
  name = "ssh-demo-lamp"
  description = "Allow SSH traffic"
}

// Creamos la regla de entrada que permite el trafico desde el puerto 22
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  cidr_ipv4 = "0.0.0.0/0"
  to_port = 22
  from_port = 22
  ip_protocol = "TCP"
  security_group_id = aws_security_group.ssh.id
}
// Creamos otro grupo de seguridad 
resource "aws_security_group" "all" {
  name = "all-demo-lamp"
  description = "Allow Egress traffic"
}

// Creamos una regla de salida para el grupo de seguridad All --> IMPORTANTE -> Cuando creemos un grupo de seguridad tenemos que asociarlo en la instancia
resource "aws_vpc_security_group_egress_rule" "all" {
  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "-1"
  security_group_id = aws_security_group.all.id
}

// Cuando creemos un grupo de seguridad es mejor hacer un destroy y volver a crearla


// Creamos otro grupo de seguridad 
resource "aws_security_group" "http" {
  name = "http-demo-lamp"
  description = "Allow http traffic"
}

// Creamos una regla de entrada para el grupo de seguridad All --> IMPORTANTE -> Cuando creemos un grupo de seguridad tenemos que asociarlo en la instancia
resource "aws_vpc_security_group_ingress_rule" "http" {
  cidr_ipv4 = "0.0.0.0/0"
  to_port = 80
  from_port = 80
  ip_protocol = "TCP"
  security_group_id = aws_security_group.http.id
}
// Creamos la instancia del servidor
resource "aws_instance" "webserver" {
  ami = "ami-0360c520857e3138f"
  instance_type = "t2.small"
  key_name = "vockey"
  vpc_security_group_ids = [aws_security_group.ssh.id, aws_security_group.all.id, aws_security_group.http.id]
  tags = {
    "Name" = "DEMO Lamp"
  }
  user_data = file("webserver_userdata.sh")
  user_data_replace_on_change = true
}
// una vez llegados a este paso tenemos que irnos dentro de aws y conectar la instancia 
// sudo systemctl status apache2 --> (no va a funcionar) --> cd /tmp/ --> ls --> tail userdata.log --> (creamos el userdata-log) --> nano userdata.log 
// Creamos la regla de entrada que permite el trafico desde el puerto 22



// Cuando creemos todos los grupos de seguridad vamos a aws y comprobamos que es lo que ha creado
// Volvemos a la instancia dentro y comporobamos con --> sudo systemctl status apache2

// Ahora nos vamos a tener que ir a la instancia y una vez dentro de ella tenemos que buscar la DNS público

// Creamos la instancia de la base de datos
resource "aws_instance" "dbserver" {
  ami = "ami-0360c520857e3138f"
  instance_type = "t2.small"
  key_name = "vockey"
  vpc_security_group_ids = [aws_security_group.ssh.id, aws_security_group.all.id]
  tags = {
    "Name" = "DEMO Lamp BBDD"
  }
  user_data = file("database_userdata.sh")
  user_data_replace_on_change = true
}
// Despues de crear el database_userdata.sh creamos la instancia de nuestro servidor de base de datos
// Una vez creado vamos a la instancia y nos conectamos y comprobamos que está el servicio corriendo --> sudo systemctl status mysql.service
// comprobamos que nos podemos conectar --> mysql -u webuser -p 
// Siguiente paso es ver las databases que tenemos --> show databases;
// Salimos de la database --> exit;
 // Entramos a mysql --> sudo mysql
 // Ahora volvemos a ver las databases que tenemos --> show databases;
 // Volvemos a entrar con el usuario y contraseña --> mysql -u webuser -p --> secret(contraseña)
 // Volvemos a usar la database con --> use webapp;