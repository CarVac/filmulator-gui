#include "basicSqlModel.h"
#include <iostream>
#include <utility>

BasicSqlModel::BasicSqlModel(QObject *parent) : SqlModel(parent) {
    //
}

void BasicSqlModel::setQuery(QSqlQuery query) {
    SqlModel::setQuery(std::move(query));
}
