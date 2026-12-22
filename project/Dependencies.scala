import sbt._

object Dependencies {

  object Pekko {
    private val version = "1.1.5"
    val stream          = "org.apache.pekko" %% "pekko-stream"           % version cross CrossVersion.for3Use2_13
    val streamKafka     = "org.apache.pekko" %% "pekko-connectors-kafka" % "1.2.0" cross CrossVersion.for3Use2_13
    val streamTestkit   = "org.apache.pekko" %% "pekko-stream-testkit"   % version % Test cross CrossVersion.for3Use2_13
    val testkit         = "org.apache.pekko" %% "pekko-testkit"          % version % Test cross CrossVersion.for3Use2_13
    val base            = Seq(stream, streamKafka)
    val test            = Seq(streamTestkit, testkit)
  }

  object Cats {
    private val version = "2.13.0"
    val core            = "org.typelevel" %% "cats-core"   % version
    val kernal          = "org.typelevel" %% "cats-kernel" % version
    val all             = Seq(core, kernal)
  }

  val kafkaClients          = "org.apache.kafka"            % "kafka-clients"           % "3.9.2"
  val scalaLogging          = "com.typesafe.scala-logging" %% "scala-logging"           % "3.9.6"
  val scalaCollectionCompat = "org.scala-lang.modules"     %% "scala-collection-compat" % "2.14.0"

  val embeddedKafka  = "io.github.embeddedkafka" %% "embedded-kafka"  % "3.9.1"  % Test cross CrossVersion.for3Use2_13
  val scalaTest      = "org.scalatest"           %% "scalatest"       % "3.2.20" % Test
  val logbackClassic = "ch.qos.logback"           % "logback-classic" % "1.6.10" % Test

  val scala3Exclusions = Seq(
    "com.typesafe.scala-logging" % "scala-logging_2.13",
    "org.scala-lang.modules"     % "scala-collection-compat_2.13"
  )

  val core = Pekko.base ++ Cats.all ++ Seq(
    kafkaClients,
    scalaLogging,
    scalaCollectionCompat
  )
  val test = Pekko.test ++ Seq(embeddedKafka, scalaTest, logbackClassic)
  val all  = core ++ test

}
