/* -------------------------------------------------------------------
 *  @doc
 *  @notice Template file apch.h
 *
 *  @copyright Arboreus (http://arboreus.systems)
 *  @author Alexandr Kirilov (http://alexandr.kirilov.me)
 *  @created 13/12/2026 at 12:00:00
 * */// --------------------------------------------------------------

#ifndef AREVENUECAT_PCH_H
#define AREVENUECAT_PCH_H

#if defined __cplusplus

#pragma once

// System includes
#include <QObject>
#include <QString>
#include <QVariant>
#include <QVariantMap>
#include <QList>
#include <QVariantList>

// Android includes
#if defined(Q_OS_ANDROID)
#include <QCoreApplication>
#include <QJniObject>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#endif

// Application includes

// Constants and defintions

// Namespace


#endif // defined __cplusplus

#endif // AREVENUECAT_PCH_H
