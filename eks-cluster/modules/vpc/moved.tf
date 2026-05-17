moved {
  from = aws_subnet.private_subnet
  to   = aws_subnet.private
}

moved {
  from = aws_subnet.public_subnet
  to   = aws_subnet.public
}

moved {
  from = aws_eip.nat_eip
  to   = aws_eip.nat
}

moved {
  from = aws_nat_gateway.nat_gateway
  to   = aws_nat_gateway.main
}

moved {
  from = aws_route_table.private_route_table
  to   = aws_route_table.private
}

moved {
  from = aws_route_table.public_route_table
  to   = aws_route_table.public
}

moved {
  from = aws_route_table_association.private_route_table_association
  to   = aws_route_table_association.private
}

moved {
  from = aws_route_table_association.public_route_table_association
  to   = aws_route_table_association.public
}
